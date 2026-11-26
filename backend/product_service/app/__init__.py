from flask import Flask, jsonify
from flask_cors import CORS

from config import Config
from .models import db


def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)

    if not app.config["SQLALCHEMY_DATABASE_URI"]:
        raise RuntimeError("DATABASE_URL is missing. Create a .env file (see .env.example).")

    # يرجّع العربي كما هو بدل \u0627...
    app.json.ensure_ascii = False

    CORS(app)
    db.init_app(app)

    from .routes import bp
    app.register_blueprint(bp)

    @app.get("/health")
    def health():
        return jsonify({"status": "ok"})

    return app
