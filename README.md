# GlowSkin

Monorepo: Flask microservices (backend) + Flutter app (frontend).

```
Glow-Skin-/
├── backend/     Flask + PostgreSQL (auth + upload services)
├── frontend/    Flutter mobile app
└── README.md
```

---

## Backend (Flask + PostgreSQL)

| Service | Folder | Port | Endpoints |
|---|---|---|---|
| Auth | `backend/auth_service/` | 5001 | POST /auth/register, /auth/verify-email, /auth/resend-code, /auth/login, /auth/forgot-password, /auth/verify-reset-code, /auth/reset-password, GET /auth/me, GET /health |
| Upload | `backend/upload_service/` | 5002 | POST /upload/check, POST /upload, POST /upload/analyze, GET /upload/&lt;id&gt;, GET /health |

Each service owns its own tables (`users` and `email_otps` for auth, `photos` for upload) and they share one PostgreSQL database for now. The upload service verifies the JWT itself with the shared `SECRET_KEY`.

### Setup (once)

```powershell
cd backend
python -m venv venv
venv\Scripts\activate          # Windows (Mac/Linux: source venv/bin/activate)
pip install -r requirements.txt
copy .env.example .env         # Mac/Linux: cp .env.example .env
```

Edit `backend/.env`: put your PostgreSQL password in `DATABASE_URL` and set a long random `SECRET_KEY`. Add `ROBOFLOW_API_KEY` to `.env` (ask the team for the key; never commit it).

### Database setup

1. Create an empty database named `glowskin` in pgAdmin.
2. Set `DATABASE_URL` in `backend/.env` with your own PostgreSQL password.
3. Start both services: the tables are created automatically. (`backend/database/dump.sql` is an optional schema-only reference.)
4. Register a new user from the app to start testing.

### Run (two terminals, venv activated in each)

```powershell
cd backend
python auth_service/app.py      # terminal 1 -> http://localhost:5001
python upload_service/app.py    # terminal 2 -> http://localhost:5002
```

If `SMTP_*` is not set in `.env`, verification codes are printed in the terminal where the auth service runs. Set `QUALITY_CHECK=off` in `.env` to disable the photo quality check while testing.

---

## Frontend (Flutter)

```powershell
cd frontend
flutter pub get
flutter run
```

- Two base URLs: `http://<host>:5001` (auth) and `http://<host>:5002` (upload).
- Android emulator host is `10.0.2.2`; a real phone uses the laptop's IPv4 (`ipconfig`) on the same Wi-Fi.
- If Flutter blocks http: add `android:usesCleartextTraffic="true"` in `AndroidManifest.xml` (dev only).
- Errors always come as `{"detail": "..."}`.

---

## API contract

### POST /auth/register (auth service)

- Request: `{"name": "Jumana", "email": "a@b.com", "password": "Test1234", "birthdate": "2003-05-20", "gender": "female"}`
  (`birthdate` as YYYY-MM-DD and `gender` are optional; password: 8+ chars with a letter and a number)
- 201: `{"id": 1, "name": "...", "email": "...", "birthdate": "...", "gender": "...", "email_verified": false}`
- 400: `{"detail": "..."}` invalid input
- 409: `{"detail": "Email already registered"}`
- A 6-digit code is sent to the email (valid 10 minutes).

### POST /auth/verify-email

- Request: `{"email": "a@b.com", "code": "123456"}`
- 200: `{"detail": "Email verified", "access_token": "...", "token_type": "bearer"}`
- 400: `{"detail": "Invalid code"}` or code expired

### POST /auth/resend-code

- Request: `{"email": "a@b.com", "purpose": "verify_email"}` (`purpose`: `verify_email` or `reset_password`)
- 429 if called within 30 seconds: `{"detail": "...", "retry_after": 12}`

### POST /auth/login

- Request: `{"email": "a@b.com", "password": "Test1234"}`
- 200: `{"access_token": "...", "token_type": "bearer"}`
- 401: `{"detail": "Email or password is incorrect"}`
- 403: `{"detail": "Email not verified", "code": "email_not_verified"}`

### Password reset

- POST /auth/forgot-password `{"email": "..."}`
- POST /auth/verify-reset-code `{"email": "...", "code": "123456"}` -> `{"reset_token": "..."}`
- POST /auth/reset-password `{"reset_token": "...", "new_password": "..."}`

### GET /auth/me

- Header: `Authorization: Bearer <access_token>`
- 200: the user object, 401 if not authenticated

### POST /upload/check and POST /upload (upload service)

- Header: `Authorization: Bearer <access_token>`
- Body: `multipart/form-data` with a field named `file` (JPG or PNG, max 5 MB)
- `/upload/check` only checks quality and saves nothing; `/upload` saves the photo.
- 201 (`/upload`): `{"id": 1, "content_type": "image/jpeg", "size_bytes": 123456, "created_at": "..."}`
- 400: no file / not a valid image
- 401: missing or invalid token
- 413: file too large
- 415: image format not JPG/PNG
- 422: quality check failed: `{"detail": "...", "code": "no_face | blurry | too_dark | ...", "metrics": {...}}`

### POST /upload/analyze (upload service)

- Header: `Authorization: Bearer <access_token>`
- Body: `multipart/form-data` with a field named `file` (JPG or PNG, max 5 MB)
- Runs the quality check, saves the photo, and predicts the skin type.
- 201: `{"photo_id": 13, "skin_type": "oily", "confidence": 0.84}`
- 422: quality check failed (same format as `/upload`)
- 502: the skin analysis service failed, try again

### GET /upload/&lt;id&gt;

Returns the image file (Bearer token, owner only).

---

## Later (deployment)

```bash
cd backend
gunicorn -w 2 -b 0.0.0.0:5001 auth_service.app:app
gunicorn -w 2 -b 0.0.0.0:5002 upload_service.app:app
```

Behind Nginx. Keep everything configurable through `.env`; never commit `.env`.
