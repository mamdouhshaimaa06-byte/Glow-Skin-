from flask import Flask, jsonify
from flask_cors import CORS

from config import Config
from .models import db


def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)

    if not app.config["SQLALCHEMY_DATABASE_URI"]:
        raise RuntimeError("DATABASE_URL is missing. Create a .env file (see .env.example).")
    if not app.config["JWT_SECRET"]:
        raise RuntimeError("SECRET_KEY is missing. It must be the same value the auth service uses.")

    # يرجّع العربي كما هو بدل \u0627...
    app.json.ensure_ascii = False

    CORS(app)
    db.init_app(app)

    from .routes import bp
    app.register_blueprint(bp)

    # الأخطاء بترجع JSON (مش صفحة HTML) عشان الـ Flutter يقدر يقراها
    from werkzeug.exceptions import HTTPException

    @app.errorhandler(HTTPException)
    def json_http_error(exc):
        return jsonify({"error": exc.name.lower(), "detail": exc.description}), exc.code

    @app.get("/health")
    def health():
        return jsonify({"status": "ok"})

    return app
