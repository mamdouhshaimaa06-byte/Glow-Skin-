"""GlowSkin - Auth service (register / login / me + email verification + password reset + Google sign-in).
Runs on port 5001."""

import os
import re
import secrets
from datetime import date, datetime, timedelta, timezone

import bcrypt
import jwt
from dotenv import load_dotenv
from flask import Flask, jsonify, request
from flask_cors import CORS
from flask_sqlalchemy import SQLAlchemy
from google.oauth2 import id_token as google_id_token
from google.auth.transport import requests as google_requests

load_dotenv()

try:  # works with `python auth_service/app.py` and with gunicorn auth_service.app:app
    from mailer import send_code
except ImportError:
    from auth_service.mailer import send_code

DATABASE_URL = os.environ["DATABASE_URL"]
SECRET_KEY = os.environ["SECRET_KEY"]
TOKEN_MINUTES = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "1440"))
GOOGLE_CLIENT_ID = os.getenv("GOOGLE_CLIENT_ID", "")  # Web client ID (used to verify Google ID tokens)

# OTP settings
OTP_TTL_MIN = 10            # code valid for 10 minutes
OTP_MAX_ATTEMPTS = 5        # wrong tries before the code is dead
OTP_RESEND_COOLDOWN = 30    # seconds (matches "Resend code in 00:30" in the app)
RESET_TOKEN_MINUTES = 10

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

    # NEW: becomes True after the user enters the code sent to their email
    email_verified = db.Column(
        db.Boolean, nullable=False, default=False, server_default="false"
    )

    created_at = db.Column(db.DateTime(timezone=True), default=utcnow)

    def to_dict(self):
        return {
            "id": self.id,
            "name": self.name,
            "email": self.email,
            "birthdate": self.birthdate.isoformat() if self.birthdate else None,
            "gender": self.gender,
            "email_verified": self.email_verified,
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


def issue_code(email: str, purpose: str):
    """Create + email a new code. Returns seconds to wait if called too soon, else None."""
    last = (
        EmailOtp.query.filter_by(email=email, purpose=purpose)
        .order_by(EmailOtp.created_at.desc())
        .first()
    )
    if last:
        wait = OTP_RESEND_COOLDOWN - (utcnow() - last.created_at).total_seconds()
        if wait > 0:
            return int(wait) + 1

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
    return None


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

@app.get("/health")
def health():
    return {"service": "auth", "status": "ok"}


@app.post("/auth/register")
def register():
    data = request.get_json(silent=True) or {}

    name = (data.get("name") or "").strip()
    email = (data.get("email") or "").strip().lower()
    password = data.get("password") or ""

    gender = data.get("gender")
    birthdate_raw = data.get("birthdate")

    if not name:
        return error("Name is required", 400)

    if not email:
        return error("Email is required", 400)

    if not EMAIL_RE.match(email):
        return error("Invalid email address", 400)

    if not valid_password(password):
        return error(PASSWORD_MSG, 400)

    birthdate = None
    if birthdate_raw:
        try:
            birthdate = date.fromisoformat(birthdate_raw)
        except (ValueError, TypeError):
            return error("birthdate must be in YYYY-MM-DD format", 400)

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
        user = existing
    else:
        user = User(
            name=name,
            email=email,
            password_hash=pw_hash,
            birthdate=birthdate,
            gender=gender,
        )
        db.session.add(user)

    db.session.commit()

    # send the verification code (if called again within 30s, the old code stays valid)
    issue_code(email, "verify_email")

    return jsonify(user.to_dict()), 201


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

    if user and not already_verified:
        wait = issue_code(email, purpose)
        if wait:
            return error(f"Please wait {wait}s before requesting a new code", 429, retry_after=wait)

    # same answer whether or not the email exists
    return jsonify({"detail": "If the email exists, a code was sent"})


@app.post("/auth/forgot-password")
def forgot_password():
    data = request.get_json(silent=True) or {}
    email = (data.get("email") or "").strip().lower()

    if not EMAIL_RE.match(email):
        return error("Invalid email address", 400)

    if User.query.filter_by(email=email).first():
        wait = issue_code(email, "reset_password")
        if wait:
            return error(f"Please wait {wait}s before requesting a new code", 429, retry_after=wait)

    return jsonify({"detail": "If the email exists, a code was sent"})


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

    Request:  {"id_token": "..."}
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
        name = (info.get("name") or email.split("@")[0])[:100]
        user = User(
            name=name,
            email=email,
            password_hash=None,
            email_verified=True,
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


@app.get("/auth/me")
def me():
    user_id = current_user_id()

    if user_id is None:
        return error("Not authenticated", 401)

    user = db.session.get(User, user_id)

    if user is None:
        return error("Not authenticated", 401)

    return jsonify(user.to_dict())


with app.app_context():
    db.create_all()  # DEV: creates missing tables (users, email_otps)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)
