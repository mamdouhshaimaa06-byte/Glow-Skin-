from functools import wraps

import jwt
from flask import current_app, jsonify, request


def jwt_required(f):
    """يتحقق من التوكن اللي جاي من الـ Auth Service ويبعت user_id للدالة."""

    @wraps(f)
    def wrapper(*args, **kwargs):
        header = request.headers.get("Authorization", "")
        if not header.startswith("Bearer "):
            return jsonify({"error": "missing token"}), 401
        token = header[7:]
        try:
            payload = jwt.decode(
                token,
                current_app.config["JWT_SECRET"],
                algorithms=[current_app.config["JWT_ALGORITHM"]],
            )
        except jwt.PyJWTError:
            return jsonify({"error": "invalid or expired token"}), 401

        # password-reset tokens (scope=reset) are not login tokens
        if payload.get("scope"):
            return jsonify({"error": "invalid or expired token"}), 401

        try:
            user_id = int(payload[current_app.config["JWT_USER_ID_FIELD"]])
        except (KeyError, TypeError, ValueError):
            return jsonify({"error": "user id not found in token"}), 401
        return f(user_id, *args, **kwargs)

    return wrapper
