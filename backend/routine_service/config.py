import os
from pathlib import Path

from dotenv import load_dotenv

_HERE = Path(__file__).resolve().parent
load_dotenv(_HERE / ".env")          # this service's own .env (wins)
load_dotenv(_HERE.parent / ".env")   # shared backend/.env (fills SECRET_KEY etc. if missing)


def _pg_url(url):
    """Force the psycopg2 driver (SQLAlchemy 2.1 defaults to psycopg v3, which is not installed)."""
    if url and url.startswith("postgres://"):
        url = "postgresql://" + url[len("postgres://"):]
    if url and url.startswith("postgresql://"):
        url = "postgresql+psycopg2://" + url[len("postgresql://"):]
    return url



class Config:
    SQLALCHEMY_DATABASE_URI = _pg_url(os.getenv("DATABASE_URL"))
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    SQLALCHEMY_ENGINE_OPTIONS = {"pool_pre_ping": True}

    # Same secret the auth service signs tokens with (SECRET_KEY in the shared backend/.env).
    # JWT_SECRET is still accepted so old .env files keep working.
    JWT_SECRET = os.getenv("JWT_SECRET") or os.getenv("SECRET_KEY", "")
    JWT_ALGORITHM = os.getenv("JWT_ALGORITHM", "HS256")
    JWT_USER_ID_FIELD = os.getenv("JWT_USER_ID_FIELD", "sub")

    PRODUCT_SERVICE_URL = os.getenv("PRODUCT_SERVICE_URL", "http://127.0.0.1:5003").rstrip("/")
    UPLOAD_SERVICE_URL = os.getenv("UPLOAD_SERVICE_URL", "http://127.0.0.1:5002").rstrip("/")
    APP_TIMEZONE = os.getenv("APP_TIMEZONE", "Africa/Cairo")
