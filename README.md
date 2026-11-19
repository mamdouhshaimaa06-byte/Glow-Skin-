# GlowSkin Backend - Microservices (Flask + PostgreSQL)

|Service|Folder|Port|Endpoints|
|-|-|-|-|
|Auth|`auth\\\_service/`|5001|`POST /auth/register`, `POST /auth/login`, `GET /auth/me`, `GET /health`|
|Upload|`upload\\\_service/`|5002|`POST /upload`, `GET /upload/<id>`, `GET /health`|

Each service owns its own tables (`users` for auth, `photos` for upload) and they share one
PostgreSQL database for now. The upload service verifies the JWT itself with the shared `SECRET\\\_KEY`.

## Setup (once)

```bash
python -m venv venv
venv\\\\Scripts\\\\activate          # Windows   (Mac/Linux: source venv/bin/activate)
pip install -r requirements.txt
copy .env.example .env         # Mac/Linux: cp .env.example .env
```

Edit `.env`: put your PostgreSQL password in `DATABASE\\\_URL` and set a long random `SECRET\\\_KEY`.
The database `glowskin` must already exist (create it in pgAdmin).

## Run (two terminals, venv activated in each)

```bash
python auth\\\_service/app.py      # terminal 1 -> http://localhost:5001
python upload\\\_service/app.py    # terminal 2 -> http://localhost:5002
```

## API contract

### POST /auth/register  (auth service)

Request: `{"name": "Jumana", "email": "a@b.com", "password": "Test1234", "birthdate": "2003-05-20", "gender": "female"}`
(`birthdate` as `YYYY-MM-DD` and `gender` are optional)

* 201: `{"id": 1, "name": "...", "email": "...", "birthdate": "...", "gender": "..."}`
* 400: `{"detail": "..."}` invalid input
* 409: `{"detail": "Email already registered"}`

### POST /auth/login  (auth service)

Request: `{"email": "a@b.com", "password": "Test1234"}`

* 200: `{"access\\\_token": "...", "token\\\_type": "bearer"}`
* 401: `{"detail": "Email or password is incorrect"}`

### POST /upload  (upload service)

Header: `Authorization: Bearer <access\\\_token>`
Body: `multipart/form-data` with a field named `file` (JPG or PNG, max 5 MB)

* 201: `{"id": 1, "content\\\_type": "image/jpeg", "size\\\_bytes": 123456, "created\\\_at": "..."}`
* 400: no file / not a valid image
* 401: missing or invalid token
* 413: file too large
* 415: image format not JPG/PNG

### Flutter notes

* Two base URLs: `http://<host>:5001` (auth) and `http://<host>:5002` (upload).
* Android emulator host is `10.0.2.2`; a real phone uses the laptop's IPv4 (`ipconfig`) on the same Wi-Fi.
* If Flutter blocks http: add `android:usesCleartextTraffic="true"` in `AndroidManifest.xml` (dev only).
* Errors always come as `{"detail": "..."}`.

## Later (deployment)

`gunicorn -w 2 -b 0.0.0.0:5001 auth\\\_service.app:app` and the same for `upload\\\_service.app:app`,
behind Nginx. Keep everything configurable through `.env`; never commit `.env`.

## **## Database setup**

1\. Create a database named glowskin in pgAdmin.

2\. Open Query Tool, load database/dump.sql, and run it.

3\. Copy .env.example to .env and set DATABASE\_URL with your own PostgreSQL password.

4\. Register a new user from the app to start testing.

