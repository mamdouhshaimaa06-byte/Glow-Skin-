"""GlowSkin - Auth service.

register (with privacy-policy consent) / email verification / login / Google sign-in /
forgot + reset password / profile (view, edit, delete account).
Runs on port 5001."""

import os
import re
import secrets
from datetime import date, datetime, timedelta, timezone

import bcrypt
import jwt
import requests
from dotenv import load_dotenv
from flask import Flask, jsonify, request
from werkzeug.exceptions import HTTPException
from flask_cors import CORS
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy.dialects.postgresql import JSONB
from google.oauth2 import id_token as google_id_token
from google.auth.transport import requests as google_requests

load_dotenv()

try:  # works with `python auth_service/app.py` and with gunicorn auth_service.app:app
    from mailer import send_code
except ImportError:
    from auth_service.mailer import send_code

DATABASE_URL = os.environ["DATABASE_URL"]
if DATABASE_URL.startswith("postgresql://"):  # SQLAlchemy 2.1 would pick psycopg v3
    DATABASE_URL = "postgresql+psycopg2://" + DATABASE_URL[len("postgresql://"):]
SECRET_KEY = os.environ["SECRET_KEY"]
TOKEN_MINUTES = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "1440"))
GOOGLE_CLIENT_ID = os.getenv("GOOGLE_CLIENT_ID", "")  # Web client ID (used to verify Google ID tokens)

# OTP settings
OTP_TTL_MIN = 10            # code valid for 10 minutes
OTP_MAX_ATTEMPTS = 5        # wrong tries before the code is dead
OTP_RESEND_COOLDOWN = 30    # seconds (matches "Resend code in 00:30" in the app)
RESET_TOKEN_MINUTES = 10

# TESTING ONLY: returns the email code in the API response as "dev_code" so automated tests
# (Postman Runner / Newman) can verify the email without reading the terminal.
# Works only while SMTP_HOST is NOT set. Never turn this on in production.
DEV_SHOW_CODES = os.getenv("DEV_SHOW_CODES", "off").lower() == "on"

# the other services (used when a user deletes their account)
UPLOAD_SERVICE_URL = os.getenv("UPLOAD_SERVICE_URL", "http://127.0.0.1:5002").rstrip("/")
PRODUCT_SERVICE_URL = os.getenv("PRODUCT_SERVICE_URL", "http://127.0.0.1:5003").rstrip("/")
ROUTINE_SERVICE_URL = os.getenv("ROUTINE_SERVICE_URL", "http://127.0.0.1:5004").rstrip("/")

# profile lists (goals, current products)
LIST_MAX_ITEMS = 30
LIST_ITEM_MAX_LEN = 100

app = Flask(__name__)
app.config["SQLALCHEMY_DATABASE_URI"] = DATABASE_URL

CORS(app)  # Restrict origins before final delivery

db = SQLAlchemy(app)

EMAIL_RE = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")


def utcnow():
    return datetime.now(timezone.utc)


class User(db.Model):
    __tablename__ = "users"

    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(
        db.String(255), unique=True, nullable=False, index=True
    )
    # NULL for accounts created through Google sign-in (they have no password)
    password_hash = db.Column(db.String(255), nullable=True)
    birthdate = db.Column(db.Date, nullable=True)
    gender = db.Column(db.String(20), nullable=True)

    # becomes True after the user enters the code sent to their email
    email_verified = db.Column(
        db.Boolean, nullable=False, default=False, server_default="false"
    )

    # privacy-policy consent (GLW-120)
    consent_accepted = db.Column(
        db.Boolean, nullable=False, default=False, server_default="false"
    )
    consent_at = db.Column(db.DateTime(timezone=True), nullable=True)

    # quick-questions answers, editable from the profile (GLW-139 / GLW-32)
    # (no allergies on purpose: the team decided not to store medical details;
    #  products show their own usage warnings instead)
    skin_goals = db.Column(JSONB, nullable=False, default=list, server_default="[]")
    current_products = db.Column(JSONB, nullable=False, default=list, server_default="[]")

    created_at = db.Column(db.DateTime(timezone=True), default=utcnow)

    def to_dict(self):
        return {
            "id": self.id,
            "name": self.name,
            "email": self.email,
            "birthdate": self.birthdate.isoformat() if self.birthdate else None,
            "gender": self.gender,
            "email_verified": self.email_verified,
            "has_password": self.password_hash is not None,
            "consent_accepted": self.consent_accepted,
            "consent_at": self.consent_at.isoformat() if self.consent_at else None,
            "skin_goals": self.skin_goals or [],
            "current_products": self.current_products or [],
            "created_at": self.created_at.isoformat() if self.created_at else None,
        }


class EmailOtp(db.Model):
    """NEW table: one row per code we send. The code itself is stored hashed."""
    __tablename__ = "email_otps"

    id = db.Column(db.Integer, primary_key=True)
    email = db.Column(db.String(255), index=True, nullable=False)
    purpose = db.Column(db.String(20), nullable=False)  # verify_email | reset_password
    code_hash = db.Column(db.String(255), nullable=False)
    attempts = db.Column(db.Integer, nullable=False, default=0)
    used = db.Column(db.Boolean, nullable=False, default=False)
    created_at = db.Column(db.DateTime(timezone=True), default=utcnow, nullable=False)
    expires_at = db.Column(db.DateTime(timezone=True), nullable=False)


# ---------------------------------------------------------------- helpers

def error(message, status, **extra):
    return jsonify({"detail": message, **extra}), status


def make_token(user_id: int) -> str:
    exp = utcnow() + timedelta(minutes=TOKEN_MINUTES)

    return jwt.encode(
        {"sub": str(user_id), "exp": exp},
        SECRET_KEY,
        algorithm="HS256"
    )


def current_user_id():
    header = request.headers.get("Authorization", "")

    if not header.startswith("Bearer "):
        return None

    try:
        payload = jwt.decode(
            header[7:],
            SECRET_KEY,
            algorithms=["HS256"]
        )
        if payload.get("scope"):  # reset tokens are not login tokens
            return None
        return int(payload["sub"])

    except (jwt.PyJWTError, KeyError, ValueError):
        return None


def valid_password(password: str) -> bool:
    return (
        len(password) >= 8
        and re.search(r"[A-Za-z]", password) is not None
        and re.search(r"\d", password) is not None
    )


PASSWORD_MSG = "Password must be at least 8 characters and include a letter and a number"
CONSENT_MSG = "You must accept the privacy policy to create an account"


def parse_birthdate(raw):
    """Returns (date, error_message)."""
    try:
        value = date.fromisoformat(raw)
    except (ValueError, TypeError):
        return None, "birthdate must be in YYYY-MM-DD format"
    if value > date.today():
        return None, "birthdate cannot be in the future"
    if value.year < 1900:
        return None, "birthdate is not valid"
    return value, None


def parse_gender(raw):
    gender = (raw or "").strip() if isinstance(raw, str) else ""
    if not gender:
        return None, "Gender is required"
    if len(gender) > 20:
        return None, "gender is too long"
    return gender, None


def parse_string_list(raw, field):
    """["Clear acne", " glow ", "clear acne"] -> ["Clear acne", "glow"]. Returns (list, error)."""
    if raw is None:
        return [], None
    if not isinstance(raw, list) or not all(isinstance(x, str) for x in raw):
        return None, f"{field} must be a list of strings"
    out, seen = [], set()
    for item in raw:
        item = item.strip()
        if not item:
            continue
        if len(item) > LIST_ITEM_MAX_LEN:
            return None, f"each {field} item must be at most {LIST_ITEM_MAX_LEN} characters"
        if item.lower() not in seen:
            seen.add(item.lower())
            out.append(item)
    if len(out) > LIST_MAX_ITEMS:
        return None, f"{field} can have at most {LIST_MAX_ITEMS} items"
    return out, None


def consent_given(data):
    return data.get("accepted_privacy_policy") is True


def dev_code_extra(code):
    """{"dev_code": "123456"} only in testing mode (see DEV_SHOW_CODES), else {}."""
    if code and DEV_SHOW_CODES and not os.getenv("SMTP_HOST"):
        return {"dev_code": code}
    return {}


def issue_code(email: str, purpose: str):
    """Create + email a new code. Returns (seconds_to_wait, None) if called too soon, else (None, code)."""
    last = (
        EmailOtp.query.filter_by(email=email, purpose=purpose)
        .order_by(EmailOtp.created_at.desc())
        .first()
    )
    if last:
        wait = OTP_RESEND_COOLDOWN - (utcnow() - last.created_at).total_seconds()
        if wait > 0:
            return int(wait) + 1, None

    # kill any older unused codes
    EmailOtp.query.filter_by(email=email, purpose=purpose, used=False).update({"used": True})

    code = f"{secrets.randbelow(1_000_000):06d}"
    db.session.add(EmailOtp(
        email=email,
        purpose=purpose,
        code_hash=bcrypt.hashpw(code.encode(), bcrypt.gensalt()).decode(),
        expires_at=utcnow() + timedelta(minutes=OTP_TTL_MIN),
    ))
    db.session.commit()

    send_code(email, code, purpose)
    return None, code


def check_code(email: str, purpose: str, code: str):
    """Returns None if the code is correct, otherwise an error message."""
    row = (
        EmailOtp.query.filter_by(email=email, purpose=purpose, used=False)
        .order_by(EmailOtp.created_at.desc())
        .first()
    )
    if row is None or row.expires_at < utcnow():
        return "Code expired, please request a new one"
    if row.attempts >= OTP_MAX_ATTEMPTS:
        return "Too many wrong attempts, please request a new code"

    row.attempts += 1
    if not bcrypt.checkpw(code.encode(), row.code_hash.encode()):
        db.session.commit()
        return "Invalid code"

    row.used = True
    db.session.commit()
    return None


def read_email_and_code(data):
    return (data.get("email") or "").strip().lower(), str(data.get("code") or "").strip()


# ---------------------------------------------------------------- routes

@app.errorhandler(HTTPException)
def json_http_error(exc):
    """404 / 405 / ... as JSON instead of an HTML page."""
    return jsonify({"detail": exc.description}), exc.code



@app.get("/health")
def health():
    return {"service": "auth", "status": "ok"}


@app.post("/auth/register")
def register():
    data = request.get_json(silent=True) or {}

    name = (data.get("name") or "").strip()
    email = (data.get("email") or "").strip().lower()
    password = data.get("password") or ""

    if not name:
        return error("Name is required", 400)

    if len(name) > 100:
        return error("Name is too long", 400)

    if not email:
        return error("Email is required", 400)

    if not EMAIL_RE.match(email):
        return error("Invalid email address", 400)

    if not valid_password(password):
        return error(PASSWORD_MSG, 400)

    if not data.get("birthdate"):
        return error("Birthdate is required", 400)
    birthdate, err = parse_birthdate(data.get("birthdate"))
    if err:
        return error(err, 400)

    gender, err = parse_gender(data.get("gender"))
    if err:
        return error(err, 400)

    if not consent_given(data):
        return error(CONSENT_MSG, 400, code="consent_required")

    pw_hash = bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()

    existing = User.query.filter_by(email=email).first()
    if existing and existing.email_verified:
        return error("Email already registered", 409)

    if existing:
        # registered before but never verified -> let them retry with fresh data
        existing.name = name
        existing.password_hash = pw_hash
        existing.birthdate = birthdate
        existing.gender = gender
        existing.consent_accepted = True
        existing.consent_at = utcnow()
        user = existing
    else:
        user = User(
            name=name,
            email=email,
            password_hash=pw_hash,
            birthdate=birthdate,
            gender=gender,
            consent_accepted=True,
            consent_at=utcnow(),
        )
        db.session.add(user)

    db.session.commit()

    # send the verification code (if called again within 30s, the old code stays valid)
    _, code = issue_code(email, "verify_email")

    return jsonify({**user.to_dict(), **dev_code_extra(code)}), 201


@app.post("/auth/verify-email")
def verify_email():
    email, code = read_email_and_code(request.get_json(silent=True) or {})

    user = User.query.filter_by(email=email).first()
    err = check_code(email, "verify_email", code) if user else "Invalid code"
    if err:
        return error(err, 400)

    user.email_verified = True
    db.session.commit()

    # log the user in right away so the app can continue without another login
    return jsonify({
        "detail": "Email verified",
        "access_token": make_token(user.id),
        "token_type": "bearer",
    })


@app.post("/auth/resend-code")
def resend_code():
    data = request.get_json(silent=True) or {}
    email = (data.get("email") or "").strip().lower()
    purpose = data.get("purpose") or "verify_email"

    if purpose not in ("verify_email", "reset_password"):
        return error("Invalid purpose", 400)

    user = User.query.filter_by(email=email).first()
    already_verified = user is not None and user.email_verified and purpose == "verify_email"

    code = None
    if user and not already_verified:
        wait, code = issue_code(email, purpose)
        if wait:
            return error(f"Please wait {wait}s before requesting a new code", 429, retry_after=wait)

    # same answer whether or not the email exists
    return jsonify({"detail": "If the email exists, a code was sent", **dev_code_extra(code)})


@app.post("/auth/forgot-password")
def forgot_password():
    data = request.get_json(silent=True) or {}
    email = (data.get("email") or "").strip().lower()

    if not EMAIL_RE.match(email):
        return error("Invalid email address", 400)

    code = None
    if User.query.filter_by(email=email).first():
        wait, code = issue_code(email, "reset_password")
        if wait:
            return error(f"Please wait {wait}s before requesting a new code", 429, retry_after=wait)

    return jsonify({"detail": "If the email exists, a code was sent", **dev_code_extra(code)})


@app.post("/auth/verify-reset-code")
def verify_reset_code():
    email, code = read_email_and_code(request.get_json(silent=True) or {})

    err = check_code(email, "reset_password", code)
    if err:
        return error(err, 400)

    reset_token = jwt.encode(
        {
            "sub": f"reset:{email}",   # not a number, so the upload service rejects it
            "scope": "reset",
            "exp": utcnow() + timedelta(minutes=RESET_TOKEN_MINUTES),
        },
        SECRET_KEY,
        algorithm="HS256",
    )
    return jsonify({"reset_token": reset_token})


@app.post("/auth/reset-password")
def reset_password():
    data = request.get_json(silent=True) or {}

    try:
        payload = jwt.decode(
            data.get("reset_token") or "", SECRET_KEY, algorithms=["HS256"]
        )
        if payload.get("scope") != "reset":
            raise jwt.InvalidTokenError()
        email = payload["sub"].split("reset:", 1)[1]
    except (jwt.PyJWTError, KeyError, IndexError):
        return error("Reset session expired, please start again", 400)

    new_password = data.get("new_password") or ""
    if not valid_password(new_password):
        return error(PASSWORD_MSG, 400)

    user = User.query.filter_by(email=email).first()
    if user is None:
        return error("Reset session expired, please start again", 400)

    user.password_hash = bcrypt.hashpw(new_password.encode(), bcrypt.gensalt()).decode()
    user.email_verified = True  # they proved they own the email
    db.session.commit()

    return jsonify({"detail": "Password updated"})


@app.post("/auth/login")
def login():
    data = request.get_json(silent=True) or {}

    email = (data.get("email") or "").strip().lower()
    password = data.get("password") or ""

    user = User.query.filter_by(email=email).first()

    if user is None:
        return error("Email or password is incorrect", 401)

    if user.password_hash is None:
        # account was created with Google sign-in, it has no password
        return error("This account uses Google sign-in", 401)

    if not bcrypt.checkpw(password.encode(), user.password_hash.encode()):
        return error("Email or password is incorrect", 401)

    if not user.email_verified:
        return error("Email not verified", 403, code="email_not_verified")

    return jsonify({
        "access_token": make_token(user.id),
        "token_type": "bearer"
    })


@app.post("/auth/google")
def google_login():
    """Login OR auto-register with a Google ID token.

    Request:  {"id_token": "...", "accepted_privacy_policy": true}
              (accepted_privacy_policy is required only the first time, when the account is created;
               without it a new user gets 400 with code "consent_required")
    Response: {"access_token": "...", "token_type": "bearer", "is_new_user": true|false}
    """
    data = request.get_json(silent=True) or {}
    token = data.get("id_token")

    if not token:
        return error("id_token is required", 400)
    if not GOOGLE_CLIENT_ID:
        return error("Google sign-in is not configured", 500)

    # 1) verify the token really comes from Google, and was issued for OUR app
    try:
        info = google_id_token.verify_oauth2_token(
            token,
            google_requests.Request(),
            GOOGLE_CLIENT_ID,
            clock_skew_in_seconds=10,
        )
    except ValueError:
        return error("Invalid Google token", 401)

    email = (info.get("email") or "").strip().lower()
    if not email or not info.get("email_verified"):
        return error("Google email is not verified", 401)

    # 2) login or auto-register
    user = User.query.filter_by(email=email).first()
    is_new_user = False

    if user is None:
        if not consent_given(data):
            return error(CONSENT_MSG, 400, code="consent_required")
        name = (info.get("name") or email.split("@")[0])[:100]
        user = User(
            name=name,
            email=email,
            password_hash=None,
            email_verified=True,
            consent_accepted=True,
            consent_at=utcnow(),
        )
        db.session.add(user)
        db.session.commit()
        is_new_user = True
    elif not user.email_verified:
        # Google proved the email belongs to this person. Drop any password that
        # was set before verification so the first (unverified) registrant
        # cannot keep logging in.
        user.email_verified = True
        user.password_hash = None
        db.session.commit()

    return jsonify({
        "access_token": make_token(user.id),
        "token_type": "bearer",
        "is_new_user": is_new_user,
    })


def current_user():
    user_id = current_user_id()
    if user_id is None:
        return None
    return db.session.get(User, user_id)


@app.get("/auth/me")
def me():
    """Profile screen data."""
    user = current_user()
    if user is None:
        return error("Not authenticated", 401)
    return jsonify(user.to_dict())


@app.patch("/auth/me")
def update_me():
    """Edit profile. Send only the fields that changed:
    {"name", "birthdate", "gender", "skin_goals": [...], "current_products": [...]}
    The quick-questions screens use this same endpoint to save their answers.
    """
    user = current_user()
    if user is None:
        return error("Not authenticated", 401)

    data = request.get_json(silent=True)
    if not isinstance(data, dict) or not data:
        return error("Nothing to update", 400)

    allowed = {"name", "birthdate", "gender", "skin_goals", "current_products"}
    unknown = sorted(set(data) - allowed)
    if unknown:
        return error(f"These fields cannot be changed here: {', '.join(unknown)}", 400)

    # validate everything first, then apply (no half-saved profile)
    changes = {}
    if "name" in data:
        name = (data["name"] or "").strip() if isinstance(data["name"], str) else ""
        if not name:
            return error("Name is required", 400)
        if len(name) > 100:
            return error("Name is too long", 400)
        changes["name"] = name
    if "birthdate" in data:
        value, err = parse_birthdate(data["birthdate"])
        if err:
            return error(err, 400)
        changes["birthdate"] = value
    if "gender" in data:
        value, err = parse_gender(data["gender"])
        if err:
            return error(err, 400)
        changes["gender"] = value
    for field in ("skin_goals", "current_products"):
        if field in data:
            value, err = parse_string_list(data[field], field)
            if err:
                return error(err, 400)
            changes[field] = value

    for field, value in changes.items():
        setattr(user, field, value)
    db.session.commit()

    return jsonify({"detail": "Profile updated", "user": user.to_dict()})


@app.post("/auth/change-password")
def change_password():
    """{"current_password": "...", "new_password": "..."}"""
    user = current_user()
    if user is None:
        return error("Not authenticated", 401)
    if user.password_hash is None:
        return error("This account uses Google sign-in", 400)

    data = request.get_json(silent=True) or {}
    current = data.get("current_password") or ""
    new_password = data.get("new_password") or ""

    if not bcrypt.checkpw(current.encode(), user.password_hash.encode()):
        return error("Current password is incorrect", 400)
    if not valid_password(new_password):
        return error(PASSWORD_MSG, 400)

    user.password_hash = bcrypt.hashpw(new_password.encode(), bcrypt.gensalt()).decode()
    db.session.commit()
    return jsonify({"detail": "Password updated"})


def _delete_user_data_everywhere(auth_header):
    """Asks every service to delete this user's data. Returns the services that failed."""
    targets = {
        "upload": f"{UPLOAD_SERVICE_URL}/analyses/me",        # photos (files too) + analyses
        "product": f"{PRODUCT_SERVICE_URL}/products/favorites",  # favorites
        "routine": f"{ROUTINE_SERVICE_URL}/routines/me",      # routines + steps + check-offs
    }
    failed = []
    for name, url in targets.items():
        try:
            resp = requests.delete(url, headers={"Authorization": auth_header}, timeout=15)
            if resp.status_code >= 300:
                failed.append(name)
        except requests.RequestException:
            failed.append(name)
    return failed


@app.delete("/auth/me")
def delete_me():
    """Deletes the account and ALL its data in every service (GLW-31).

    Password accounts must send {"password": "..."}; Google accounts send nothing.
    If any service cannot delete the data, the account is kept (so the user can retry).
    """
    user = current_user()
    if user is None:
        return error("Not authenticated", 401)

    if user.password_hash is not None:
        password = (request.get_json(silent=True) or {}).get("password") or ""
        if not bcrypt.checkpw(password.encode(), user.password_hash.encode()):
            return error("Password is incorrect", 400, code="wrong_password")

    failed = _delete_user_data_everywhere(request.headers["Authorization"])
    if failed:
        return error(
            "Could not delete all your data, please try again",
            502,
            failed_services=failed,
        )

    EmailOtp.query.filter_by(email=user.email).delete()
    db.session.delete(user)
    db.session.commit()
    return jsonify({"detail": "Account deleted"})


if os.getenv("DB_AUTO_CREATE", "on").lower() == "on":  # set to off in production
    with app.app_context():
        db.create_all()  # DEV: creates missing tables (users, email_otps)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)
