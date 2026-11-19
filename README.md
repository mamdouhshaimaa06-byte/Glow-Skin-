# GlowSkin Backend - Microservices (Flask + PostgreSQL)

| Service | Folder | Port | Endpoints |
|---|---|---|---|
| Auth | `auth_service/` | 5001 | `POST /auth/register`, `POST /auth/login`, `GET /auth/me`, `GET /health` |
| Upload | `upload_service/` | 5002 | `POST /upload`, `POST /upload/check`, `GET /upload/<id>`, `GET /health` |

Each service owns its own tables (`users` for auth, `photos` for upload) and they share one
PostgreSQL database for now. The upload service verifies the JWT itself with the shared `SECRET_KEY`.

## Setup (once)
```bash
python -m venv venv
venv\Scripts\activate          # Windows   (Mac/Linux: source venv/bin/activate)
pip install -r requirements.txt
copy .env.example .env         # Mac/Linux: cp .env.example .env
```
Edit `.env`: put your PostgreSQL password in `DATABASE_URL` and set a long random `SECRET_KEY`.
The database `glowskin` must already exist (create it in pgAdmin).

## Run (two terminals, venv activated in each)
```bash
python auth_service/app.py      # terminal 1 -> http://localhost:5001
python upload_service/app.py    # terminal 2 -> http://localhost:5002
```

## API contract

### POST /auth/register  (auth service)
Request: `{"name": "Jumana", "email": "a@b.com", "password": "Test1234", "birthdate": "2003-05-20", "gender": "female"}`
(`birthdate` as `YYYY-MM-DD` and `gender` are optional)
- 201: `{"id": 1, "name": "...", "email": "...", "birthdate": "...", "gender": "..."}`
- 400: `{"detail": "..."}` invalid input
- 409: `{"detail": "Email already registered"}`

### POST /auth/login  (auth service)
Request: `{"email": "a@b.com", "password": "Test1234"}`
- 200: `{"access_token": "...", "token_type": "bearer"}`
- 401: `{"detail": "Email or password is incorrect"}`

### POST /upload  (upload service)
Header: `Authorization: Bearer <access_token>`
Body: `multipart/form-data` with a field named `file` (JPG or PNG, max 5 MB)
- 201: `{"id": 1, "content_type": "image/jpeg", "size_bytes": 123456, "created_at": "..."}`
- 400: no file / not a valid image
- 401: missing or invalid token
- 413: file too large
- 415: image format not JPG/PNG
- 422: photo quality check failed (see below). Body: `{"detail": "<message to show the user>", "code": "<code>", "metrics": {...}}`

Quality check codes (checked in this order): `low_resolution`, `too_dark`, `too_bright`, `blurry`, `no_face`, `face_too_small`.
The thresholds are constants at the top of `upload_service/quality.py`; tune them with real photos.
Set `QUALITY_CHECK=off` in `.env` to disable the check while testing.

### POST /upload/check  (upload service)
Same request as `/upload`, but nothing is saved. Returns 200 with
`{"ok": true/false, "code": ..., "message": ..., "metrics": {"brightness": .., "blur_score": .., "faces_found": .., ...}}`.
Useful for tuning thresholds and for letting the app pre-check a photo.

### Flutter notes
- Two base URLs: `http://<host>:5001` (auth) and `http://<host>:5002` (upload).
- Android emulator host is `10.0.2.2`; a real phone uses the laptop's IPv4 (`ipconfig`) on the same Wi-Fi.
- If Flutter blocks http: add `android:usesCleartextTraffic="true"` in `AndroidManifest.xml` (dev only).
- Errors always come as `{"detail": "..."}`.

## Later (deployment)
`gunicorn -w 2 -b 0.0.0.0:5001 auth_service.app:app` and the same for `upload_service.app:app`,
behind Nginx. Keep everything configurable through `.env`; never commit `.env`.
