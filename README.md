# &#x20;# GlowSkin Backend - Microservices (Flask + PostgreSQL)

# 

# | Service | Folder | Port | Endpoints |

# |---|---|---|---|

# | Auth | `auth\_service/` | 5001 | `POST /auth/register`, `/auth/verify-email`, `/auth/resend-code`, `/auth/login`, `/auth/forgot-password`, `/auth/verify-reset-code`, `/auth/reset-password`, `GET /auth/me`, `GET /health` |

# | Upload | `upload\_service/` | 5002 | `POST /upload/check`, `POST /upload`, `GET /upload/<id>`, `GET /health` |

# 

# Each service owns its own tables (`users` and `email\_otps` for auth, `photos` for upload) and they share one

# PostgreSQL database for now. The upload service verifies the JWT itself with the shared `SECRET\_KEY`.

# 

# \## Setup (once)

# 

# ```bash

# python -m venv venv

# venv\\Scripts\\activate          # Windows   (Mac/Linux: source venv/bin/activate)

# pip install -r requirements.txt

# copy .env.example .env         # Mac/Linux: cp .env.example .env

# ```

# 

# Edit `.env`: put your PostgreSQL password in `DATABASE\_URL` and set a long random `SECRET\_KEY`.

# 

# \## Database setup

# 

# 1\. Create an empty database named `glowskin` in pgAdmin.

# 2\. Set `DATABASE\_URL` in `.env` with your own PostgreSQL password.

# 3\. Start both services: the tables are created automatically.

# &#x20;  (`database/dump.sql` is an optional schema-only reference.)

# 4\. Register a new user from the app to start testing.

# 

# \## Run (two terminals, venv activated in each)

# 

# ```bash

# python auth\_service/app.py      # terminal 1 -> http://localhost:5001

# python upload\_service/app.py    # terminal 2 -> http://localhost:5002

# ```

# 

# If `SMTP\_\*` is not set in `.env`, verification codes are \*\*printed in the terminal\*\* where the auth service runs.

# Set `QUALITY\_CHECK=off` in `.env` to disable the photo quality check while testing.

# 

# \## API contract

# 

# \*\*POST /auth/register\*\* (auth service)

# \- Request: `{"name": "Jumana", "email": "a@b.com", "password": "Test1234", "birthdate": "2003-05-20", "gender": "female"}`

# &#x20; (`birthdate` as `YYYY-MM-DD` and `gender` are optional; password: 8+ chars with a letter and a number)

# \- 201: `{"id": 1, "name": "...", "email": "...", "birthdate": "...", "gender": "...", "email\_verified": false}`

# \- 400: `{"detail": "..."}` invalid input

# \- 409: `{"detail": "Email already registered"}`

# \- A 6-digit code is sent to the email (valid 10 minutes).

# 

# \*\*POST /auth/verify-email\*\*

# \- Request: `{"email": "a@b.com", "code": "123456"}`

# \- 200: `{"detail": "Email verified", "access\_token": "...", "token\_type": "bearer"}`

# \- 400: `{"detail": "Invalid code"}` or code expired

# 

# \*\*POST /auth/resend-code\*\*

# \- Request: `{"email": "a@b.com", "purpose": "verify\_email"}` (`purpose`: `verify\_email` or `reset\_password`)

# \- 429 if called within 30 seconds: `{"detail": "...", "retry\_after": 12}`

# 

# \*\*POST /auth/login\*\*

# \- Request: `{"email": "a@b.com", "password": "Test1234"}`

# \- 200: `{"access\_token": "...", "token\_type": "bearer"}`

# \- 401: `{"detail": "Email or password is incorrect"}`

# \- 403: `{"detail": "Email not verified", "code": "email\_not\_verified"}`

# 

# \*\*Password reset\*\*

# 1\. `POST /auth/forgot-password` `{"email": "..."}`

# 2\. `POST /auth/verify-reset-code` `{"email": "...", "code": "123456"}` -> `{"reset\_token": "..."}`

# 3\. `POST /auth/reset-password` `{"reset\_token": "...", "new\_password": "..."}`

# 

# \*\*GET /auth/me\*\*

# \- Header: `Authorization: Bearer <access\_token>`

# \- 200: the user object, 401 if not authenticated

# 

# \*\*POST /upload/check\*\* and \*\*POST /upload\*\* (upload service)

# \- Header: `Authorization: Bearer <access\_token>`

# \- Body: `multipart/form-data` with a field named `file` (JPG or PNG, max 5 MB)

# \- `/upload/check` only checks quality and saves nothing; `/upload` saves the photo.

# \- 201 (`/upload`): `{"id": 1, "content\_type": "image/jpeg", "size\_bytes": 123456, "created\_at": "..."}`

# \- 400: no file / not a valid image

# \- 401: missing or invalid token

# \- 413: file too large

# \- 415: image format not JPG/PNG

# \- 422: quality check failed: `{"detail": "...", "code": "no\_face | blurry | too\_dark | ...", "metrics": {...}}`

# 

# \*\*GET /upload/<id>\*\*: returns the image file (Bearer token, owner only).

# 

# \## Flutter notes

# 

# \- Two base URLs: `http://<host>:5001` (auth) and `http://<host>:5002` (upload).

# \- Android emulator host is `10.0.2.2`; a real phone uses the laptop's IPv4 (`ipconfig`) on the same Wi-Fi.

# \- If Flutter blocks http: add `android:usesCleartextTraffic="true"` in `AndroidManifest.xml` (dev only).

# \- Errors always come as `{"detail": "..."}`.

# 

# \## Later (deployment)

# 

# `gunicorn -w 2 -b 0.0.0.0:5001 auth\_service.app:app` and the same for `upload\_service.app:app`,

# behind Nginx. Keep everything configurable through `.env`; never commit `.env`.

