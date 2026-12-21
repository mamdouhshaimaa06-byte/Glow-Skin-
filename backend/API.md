# GlowSkin Backend – API

4 خدمات. كل الطلبات اللي عليها 🔒 محتاجة `Authorization: Bearer <access_token>`.
كل الأخطاء بترجع JSON فيه `detail` (auth / upload) أو `error` (products / routine)، وأحيانًا `code`.

| الخدمة | البورت | تشغيل (من فولدر `backend`) |
|---|---|---|
| Auth | 5001 | `python auth_service/app.py` |
| Upload + Analysis | 5002 | `python upload_service/app.py` |
| Products | 5003 | `cd product_service && python run.py` |
| Routine | 5004 | `cd routine_service && python run.py` |

> ⚠️ للـ Flutter: الحاجات المعلّمة **(جديد)** أو **(اتغيّر)** محتاجة تعديل في التطبيق.

---

## Auth – :5001

### `POST /auth/register` **(اتغيّر)**
```json
{"name": "Jumana", "email": "j@x.com", "password": "Glowy1234",
 "birthdate": "2003-05-10", "gender": "female", "accepted_privacy_policy": true}
```
- `birthdate` و `gender` بقوا **إجباريين**. `birthdate` بصيغة `YYYY-MM-DD` ومش في المستقبل.
- `accepted_privacy_policy` لازم تكون `true` بالظبط، وإلا `400` و `code: "consent_required"`.
- الباسورد: 8 حروف على الأقل وفيها حرف ورقم.
- `201` → بيانات المستخدم + بيتبعت كود تأكيد للإيميل. `409` لو الإيميل متسجل ومتأكد.

### `POST /auth/verify-email` → `{"email","code"}` → `{"access_token"}`
### `POST /auth/resend-code` → `{"email","purpose": "verify_email"|"reset_password"}` (`429` + `retry_after` لو بدري)
### `POST /auth/login` → `{"email","password"}` → `{"access_token"}`
`401` بيانات غلط · `403` + `code: "email_not_verified"`

### `POST /auth/google` **(اتغيّر)**
`{"id_token": "...", "accepted_privacy_policy": true}` – الموافقة مطلوبة **أول مرة بس** (لما الأكونت يتعمل).
مستخدم جديد من غيرها → `400` + `code: "consent_required"`: اعرضي الـ checkbox وابعتي الطلب تاني.

### Forgot password
`POST /auth/forgot-password {"email"}` → `POST /auth/verify-reset-code {"email","code"}` → `{"reset_token"}` → `POST /auth/reset-password {"reset_token","new_password"}`

### 🔒 `GET /auth/me` **(اتغيّر – حقول جديدة)**
```json
{"id": 1, "name": "Jumana", "email": "j@x.com", "birthdate": "2003-05-10", "gender": "female",
 "email_verified": true, "has_password": true, "consent_accepted": true, "consent_at": "...",
 "skin_goals": ["Clear acne"], "current_products": ["CeraVe cleanser"],
 "created_at": "..."}
```

### 🔒 `PATCH /auth/me` **(جديد)** – تعديل الـ profile + حفظ إجابات الـ quick questions
ابعتي الحقول اللي اتغيرت بس: `name`, `birthdate`, `gender`, `skin_goals`, `current_products`
(الاتنين الأخيرين lists of strings). **مفيش حساسية**: الفريق قرر ما نخزّنش تفاصيل طبية، والمنتجات بتعرض تحذيراتها بنفسها. → `{"detail": "Profile updated", "user": {...}}`
الإيميل والباسورد مش بيتغيروا من هنا (`400`).

### 🔒 `POST /auth/change-password` **(جديد)** → `{"current_password","new_password"}`

### 🔒 `DELETE /auth/me` **(جديد)** – حذف الأكونت وكل بياناته
Body: `{"password": "..."}` (أكونتات Google من غير body).
بيمسح: الصور (والملفات نفسها) + التحليلات + المفضلة + الروتين وعلامات الإنجاز + الأكونت.
`400` + `code: "wrong_password"` · `502` لو خدمة مش راضية تمسح (الأكونت بيفضل موجود، جربي تاني).
رسالة التأكيد قبل الحذف مسؤولية التطبيق.

---

## Upload + Analysis – :5002

### 🔒 `POST /upload/check` – فحص جودة الصورة بس (form-data, key = `file`)
### 🔒 `POST /upload/analyze` **(اتغيّر)** – form-data, key = `file` (JPG/PNG، حد أقصى 5MB)
```json
{"analysis_id": 12, "photo_id": 30, "skin_type": "Oily", "confidence": 0.88, "skin_score": 75,
 "created_at": "...",
 "concerns": [
   {"name": "Acne", "key": "acne", "confidence": 0.91, "severity": "High", "level": 3},
   {"name": "Dark spots", "key": "dark_spots", "confidence": 0.7, "severity": "Moderate", "level": 2}]}
```
- `concerns` بقت المشاكل **المكتشفة بس** (confidence ≥ 0.5)، ولكل واحدة `severity`: `Mild` / `Moderate` / `High`.
- التحليل بيتحفظ تلقائي في التاريخ.
- `422` صورة سيئة (`code`: `too_dark`, `blurry`, `no_face`, `multiple_faces`, `face_too_small`, ...) · `413` كبيرة · `415` نوع غلط · `502` الموديل فشل.

### 🔒 `GET /analyses?page=1&per_page=20` – التاريخ، الأحدث الأول
`{"items": [{"id","photoId","imagePath","skinType","confidence","concerns":[...severity],"concernNames","skinScore","createdAt"}], "total", "page", "perPage"}`

### 🔒 `GET /analyses/<id>` – تفاصيل تحليل (من غير ما يشغّل الموديل)
### 🔒 `GET /upload/<photoId>` – الصورة نفسها (استخدمي `imagePath` + التوكن)

### 🔒 `GET /analyses/progress?days=90` **(اتغيّر)** – الرسم
```json
{"enoughData": true, "count": 3, "firstScore": 75, "latestScore": 95, "change": 20,
 "points": [{"id": 1, "date": "...", "skinScore": 75}, ...],
 "problems": [{"key": "acne", "name": "Acne",
               "series": [{"analysisId": 1, "date": "...", "severity": "High", "level": 3}, ...]}],
 "severityLevels": {"None": 0, "Mild": 1, "Moderate": 2, "High": 3}}
```
خط لكل مشكلة في `problems`. لو المشكلة مش موجودة في تحليل معين: `level: 0` و `severity: null`.
`enoughData: false` (أقل من تحليلين) = اعرضي الـ empty state.

---

## Products – :5003

كل الطلبات بتقبل `?lang=ar|en` **(جديد)** أو header `Accept-Language`. الافتراضي عربي.
`name` و `description` و `warning` وأسماء المكونات بيرجعوا باللغة المطلوبة، و`nameEn` و`descriptionEn` و`warningEn` بيفضلوا موجودين.

**تحذيرات المنتج (جديد):** كل منتج فيه `warning`: نص التحذير، أو `null` لو المنتج مالوش تحذير.
لو مش `null` اعرضيه مع المنتج (في التفاصيل، المفضلة، وخطوات الروتين، لأن الروتين بيرجّع نفس بيانات المنتج).

- `GET /products` – فلاتر: `step`, `category`, `skinType`, `concern`, `brand`, `q`, `ids=1,2,3`
- `GET /products/<id>` – التفاصيل + أول 4 مكونات + `totalIngredients`
- `GET /products/<id>/ingredients` – كل المكونات
- `GET /products/<id>/similar`

### المفضلة 🔒
- `GET /products/favorites`
- `POST /products/<id>/favorite` (مفيش تكرار) · `DELETE /products/<id>/favorite` · `GET /products/<id>/favorite` → `{"favorite": true|false}`

---

## Routine – :5004 🔒

### `POST /routines/generate` **(اتغيّر)**
- **من غير body**: بيولّد الروتين من **آخر تحليل محفوظ** للمستخدم (ده اللي المفروض التطبيق يستخدمه بعد التحليل).
  مفيش تحليل → `404` + `code: "no_analysis"`.
- أو body صريح: `{"skinType": "Oily", "concerns": ["Acne", "Dark spots"]}`
- الرد: `{"morning": {...}, "evening": {...}, "ignoredConcerns": [], "source": "analysis:12"}`

### `GET /routines/me?period=morning|evening&lang=en`
`{"period","isSaved","skinType","concerns","progress": {"completed","total"},
  "steps": [{"id","order","stepType","stepLabel","productId","completed","product": {...}}]}`
الصبح: cleanse → treat → moisturize → protect (واقي شمس). بالليل: من غير واقي شمس.

### `PATCH /routines/steps/<stepId>/complete` → body اختياري `{"completed": false}` لإلغاء العلامة
العلامات بتتحفظ لليوم (بتوقيت مصر) وبتتصفّر تلقائي في اليوم الجديد.

### `POST /routines/save` – زرار "حفظ روتيني"
### `GET /routines/progress?days=7` – `{"days": [{"date","completed","total"}], "streak"}`
