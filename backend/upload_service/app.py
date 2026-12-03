"""GlowSkin - Upload service (photo upload). Runs on port 5002.

It does NOT call the auth service: it verifies the JWT itself using the shared SECRET_KEY.
It also does not touch the auth service's tables (photos.user_id is just a number).
"""
import os
import uuid
from datetime import datetime, timezone
import time
from concurrent.futures import ThreadPoolExecutor  # 👈 جديد

import jwt
from dotenv import load_dotenv
from flask import Flask, jsonify, request, send_from_directory
from flask_cors import CORS
from flask_sqlalchemy import SQLAlchemy
from PIL import Image

try:
    from upload_service.quality import check_image_quality
    from upload_service.ai_model.inference import (
        predict_skin_type,
        predict_skin_concerns,  # 👈 ضيفنا
    )
except ImportError:
    from quality import check_image_quality
    from ai_model.inference import (
        predict_skin_type,
        predict_skin_concerns,  # 👈 ضيفنا
    )

load_dotenv()

DATABASE_URL = os.environ["DATABASE_URL"]
SECRET_KEY = os.environ["SECRET_KEY"]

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


def error(message, status):
    return jsonify({"detail": message}), status


def current_user_id():
    header = request.headers.get("Authorization", "")
    if not header.startswith("Bearer "):
        return None
    try:
        payload = jwt.decode(header[7:], SECRET_KEY, algorithms=["HS256"])
        return int(payload["sub"])
    except (jwt.PyJWTError, KeyError, ValueError):
        return None


@app.errorhandler(413)
def too_large(_):
    return error(f"File too large (max {MAX_MB} MB)", 413)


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
    total_start = time.time()
    print("⏱️ [BACKEND] ========== ANALYZE START ==========")

    user_id = current_user_id()
    if user_id is None:
        return error("Not authenticated", 401)

    load_start = time.time()
    file, fmt, err = load_uploaded_image()
    print(f"⏱️ [BACKEND] Load image: {(time.time() - load_start) * 1000:.0f}ms")
    if err:
        return err

    if QUALITY_CHECK_ON:
        qc_start = time.time()
        result = run_quality_check(file)
        print(f"⏱️ [BACKEND] Quality check: {(time.time() - qc_start) * 1000:.0f}ms")
        if not result["ok"]:
            return jsonify({
                "detail": result["message"],
                "code": result["code"],
                "metrics": result["metrics"],
            }), 422

    save_start = time.time()
    filename = f"{uuid.uuid4().hex}.{ALLOWED_FORMATS[fmt]}"
    path = os.path.join(UPLOAD_DIR, filename)
    file.save(path)
    print(f"⏱️ [BACKEND] Save image: {(time.time() - save_start) * 1000:.0f}ms")

    # ============ تشغيل الموديلين في نفس الوقت (ThreadPoolExecutor) ============
    try:
        with ThreadPoolExecutor(max_workers=2) as executor:
            future_skin_type = executor.submit(predict_skin_type, path)
            future_concerns = executor.submit(predict_skin_concerns, path)

            # الموديل الأول (Skin Type) — إجباري
            ai_start = time.time()
            try:
                prediction = future_skin_type.result()
                print(f"⏱️ [BACKEND] Skin type prediction: {(time.time() - ai_start) * 1000:.0f}ms")
            except Exception as exc:
                print(f"Skin type analysis failed: {exc}")
                os.remove(path)
                return error("Skin analysis failed, please try again", 502)

            # الموديل التاني (Skin Concerns) — اختياري (لو فشل، مش هنفشل الطلب)
            concerns_start = time.time()
            concerns_result = {"concerns": []}
            try:
                concerns_result = future_concerns.result()
                print(f"⏱️ [BACKEND] Skin concerns prediction: {(time.time() - concerns_start) * 1000:.0f}ms")
            except Exception as exc:
                print(f"⚠️ Skin concerns failed (non-fatal): {exc}")
    except Exception as exc:
        print(f"ThreadPool error: {exc}")
        os.remove(path)
        return error("Analysis failed, please try again", 500)

    # ============ حفظ الصورة في الداتابيز ============
    db_start = time.time()
    photo = Photo(
        user_id=user_id,
        filename=filename,
        original_name=file.filename[:255],
        content_type="image/jpeg" if fmt == "JPEG" else "image/png",
        size_bytes=os.path.getsize(path),
    )
    db.session.add(photo)
    db.session.commit()
    print(f"⏱️ [BACKEND] DB save: {(time.time() - db_start) * 1000:.0f}ms")

    print(f"⏱️ [BACKEND] TOTAL: {(time.time() - total_start) * 1000:.0f}ms")
    print("⏱️ [BACKEND] ========== ANALYZE END ==========")

    return jsonify({
        "photo_id": photo.id,
        "skin_type": prediction["skin_type"],
        "confidence": prediction["confidence"],
        "concerns": concerns_result.get("concerns", []),
    }), 201


with app.app_context():
    db.create_all()

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5002)