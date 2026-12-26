"""GlowSkin - Upload service (photo upload). Runs on port 5002.

It does NOT call the auth service: it verifies the JWT itself using the shared SECRET_KEY.
It also does not touch the auth service's tables (photos.user_id is just a number).
"""
import logging
import os
import time
import uuid
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone

import jwt
from dotenv import load_dotenv
from flask import Flask, jsonify, request, send_from_directory
from werkzeug.exceptions import HTTPException
from flask_cors import CORS
from flask_sqlalchemy import SQLAlchemy
from PIL import Image

try:
    from upload_service.quality import check_image_quality
    from upload_service.ai_model.inference import predict_skin_type, predict_skin_concerns
    from upload_service.analyses import init_analyses
    from upload_service.scoring import compute_skin_score, detected_concerns, to_jsonable, top_concerns
except ImportError:
    from quality import check_image_quality
    from ai_model.inference import predict_skin_type, predict_skin_concerns
    from analyses import init_analyses
    from scoring import compute_skin_score, detected_concerns, to_jsonable, top_concerns

load_dotenv()

DATABASE_URL = os.environ["DATABASE_URL"]
if DATABASE_URL.startswith("postgresql://"):  # SQLAlchemy 2.1 would pick psycopg v3
    DATABASE_URL = "postgresql+psycopg2://" + DATABASE_URL[len("postgresql://"):]
SECRET_KEY = os.environ["SECRET_KEY"]
DB_AUTO_CREATE = os.getenv("DB_AUTO_CREATE", "on").lower() == "on"  # off in production

logging.basicConfig(level=os.getenv("LOG_LEVEL", "INFO"))
log = logging.getLogger("upload_service")

MAX_MB = 5
QUALITY_CHECK_ON = os.getenv("QUALITY_CHECK", "on").lower() == "on"
ALLOWED_FORMATS = {"JPEG": "jpg", "PNG": "png"}
UPLOAD_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "uploads")
os.makedirs(UPLOAD_DIR, exist_ok=True)

app = Flask(__name__)
app.config["SQLALCHEMY_DATABASE_URI"] = DATABASE_URL
app.config["MAX_CONTENT_LENGTH"] = MAX_MB * 1024 * 1024
CORS(app)
db = SQLAlchemy(app)


class Photo(db.Model):
    __tablename__ = "photos"

    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, nullable=False, index=True)
    filename = db.Column(db.String(100), nullable=False)
    original_name = db.Column(db.String(255))
    content_type = db.Column(db.String(50), nullable=False)
    size_bytes = db.Column(db.Integer, nullable=False)
    created_at = db.Column(
        db.DateTime(timezone=True), default=lambda: datetime.now(timezone.utc)
    )

    def to_dict(self):
        return {
            "id": self.id,
            "content_type": self.content_type,
            "size_bytes": self.size_bytes,
            "created_at": self.created_at.isoformat() if self.created_at else None,
        }


def error(message, status, **extra):
    return jsonify({"detail": message, **extra}), status


def current_user_id():
    header = request.headers.get("Authorization", "")
    if not header.startswith("Bearer "):
        return None
    try:
        payload = jwt.decode(header[7:], SECRET_KEY, algorithms=["HS256"])
        if payload.get("scope"):  # reset tokens are not login tokens
            return None
        return int(payload["sub"])
    except (jwt.PyJWTError, KeyError, ValueError):
        return None


@app.errorhandler(HTTPException)
def json_http_error(exc):
    """404 / 405 / ... as JSON instead of an HTML page."""
    if exc.code == 413:
        return error(f"File too large (max {MAX_MB} MB)", 413)
    return jsonify({"detail": exc.description}), exc.code


@app.get("/health")
def health():
    return {"service": "upload", "status": "ok"}


def load_uploaded_image():
    """Validates the uploaded file. Returns (file, format, error_response)."""
    file = request.files.get("file")
    if file is None or not file.filename:
        return None, None, error("No file provided (the form field name must be 'file')", 400)

    try:
        probe = Image.open(file.stream)
        probe.verify()
        fmt = probe.format
    except Exception:
        return None, None, error("File is not a valid image", 400)

    if fmt not in ALLOWED_FORMATS:
        return None, None, error("Only JPG and PNG images are allowed", 415)

    file.stream.seek(0)
    return file, fmt, None


def run_quality_check(file):
    """Runs the quality check on an already validated file."""
    file.stream.seek(0)
    img = Image.open(file.stream)
    img.load()
    result = check_image_quality(img)
    file.stream.seek(0)
    return result


@app.post("/upload/check")
def check_only():
    """Dry run: checks the photo quality but does NOT save anything."""
    if current_user_id() is None:
        return error("Not authenticated", 401)
    file, _, err = load_uploaded_image()
    if err:
        return err
    return jsonify(run_quality_check(file))


@app.post("/upload")
def upload():
    user_id = current_user_id()
    if user_id is None:
        return error("Not authenticated", 401)

    file, fmt, err = load_uploaded_image()
    if err:
        return err

    if QUALITY_CHECK_ON:
        result = run_quality_check(file)
        if not result["ok"]:
            return (
                jsonify(
                    {
                        "detail": result["message"],
                        "code": result["code"],
                        "metrics": result["metrics"],
                    }
                ),
                422,
            )

    filename = f"{uuid.uuid4().hex}.{ALLOWED_FORMATS[fmt]}"
    path = os.path.join(UPLOAD_DIR, filename)
    file.save(path)

    photo = Photo(
        user_id=user_id,
        filename=filename,
        original_name=file.filename[:255],
        content_type="image/jpeg" if fmt == "JPEG" else "image/png",
        size_bytes=os.path.getsize(path),
    )
    db.session.add(photo)
    db.session.commit()
    return jsonify(photo.to_dict()), 201


@app.get("/upload/<int:photo_id>")
def get_photo(photo_id):
    """Returns the image file, only to the user who uploaded it."""
    user_id = current_user_id()
    if user_id is None:
        return error("Not authenticated", 401)
    photo = db.session.get(Photo, photo_id)
    if photo is None or photo.user_id != user_id:
        return error("Photo not found", 404)
    return send_from_directory(UPLOAD_DIR, photo.filename, mimetype=photo.content_type)


@app.post("/upload/analyze")
def analyze():
    """Runs both models, saves the photo + the analysis (history), returns the result."""
    total_start = time.time()

    user_id = current_user_id()
    if user_id is None:
        return error("Not authenticated", 401)

    file, fmt, err = load_uploaded_image()
    if err:
        return err

    if QUALITY_CHECK_ON:
        result = run_quality_check(file)
        if not result["ok"]:
            return jsonify({
                "detail": result["message"],
                "code": result["code"],
                "metrics": result["metrics"],
            }), 422

    filename = f"{uuid.uuid4().hex}.{ALLOWED_FORMATS[fmt]}"
    path = os.path.join(UPLOAD_DIR, filename)
    file.save(path)

    # both models run at the same time
    with ThreadPoolExecutor(max_workers=2) as executor:
        future_skin_type = executor.submit(predict_skin_type, path)
        future_concerns = executor.submit(predict_skin_concerns, path)

        # skin type model: required
        try:
            prediction = future_skin_type.result()
        except Exception as exc:
            log.exception("Skin type analysis failed")
            os.remove(path)
            if "quota" in str(exc).lower():  # Hugging Face ZeroGPU daily limit
                return error(
                    "The AI model is busy right now (daily limit reached), please try again later",
                    503,
                    code="model_quota_exceeded",
                )
            return error("Skin analysis failed, please try again", 502)

        # concerns model: optional (a failure does not fail the request)
        try:
            concerns = future_concerns.result().get("concerns", [])
        except Exception:
            log.exception("Skin concerns analysis failed (non-fatal)")
            concerns = []

    # keep only the detected problems, each with its severity (Mild / Moderate / High)
    raw_concerns = to_jsonable(concerns)
    top = top_concerns(raw_concerns)  # result page shows the top 3
    concerns = detected_concerns(raw_concerns)
    skin_score = compute_skin_score(concerns)

    photo = Photo(
        user_id=user_id,
        filename=filename,
        original_name=file.filename[:255],
        content_type="image/jpeg" if fmt == "JPEG" else "image/png",
        size_bytes=os.path.getsize(path),
    )
    db.session.add(photo)
    db.session.flush()  # gives photo.id without a second commit

    analysis = Analysis(
        user_id=user_id,
        photo_id=photo.id,
        skin_type=str(prediction["skin_type"])[:30],
        confidence=prediction["confidence"],
        concerns=concerns,
        skin_score=skin_score,
    )
    db.session.add(analysis)
    db.session.commit()

    log.info("analyze user=%s took %.0fms", user_id, (time.time() - total_start) * 1000)

    return jsonify({
        "analysis_id": analysis.id,
        "photo_id": photo.id,
        "skin_type": prediction["skin_type"],
        "confidence": prediction["confidence"],
        "concerns": concerns,
        "top_concerns": top,
        "skin_score": skin_score,
        "created_at": analysis.created_at.isoformat() if analysis.created_at else None,
    }), 201


# history + progress chart endpoints: GET /analyses, /analyses/progress, /analyses/<id>
Analysis = init_analyses(app, db, current_user_id, error)


@app.delete("/analyses/me")
def delete_my_data():
    """Deletes ALL the user's analyses and photos (rows + image files).
    Called by the auth service when the user deletes their account."""
    user_id = current_user_id()
    if user_id is None:
        return error("Not authenticated", 401)

    photos = Photo.query.filter_by(user_id=user_id).all()
    deleted_analyses = Analysis.query.filter_by(user_id=user_id).delete()
    for photo in photos:
        db.session.delete(photo)
    db.session.commit()

    for photo in photos:  # files after the commit, so a DB error never leaves rows without files
        try:
            os.remove(os.path.join(UPLOAD_DIR, photo.filename))
        except FileNotFoundError:
            pass

    return jsonify({"deletedAnalyses": deleted_analyses, "deletedPhotos": len(photos)})


if DB_AUTO_CREATE:
    with app.app_context():
        db.create_all()  # DEV: creates missing tables (photos, analyses)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5002)