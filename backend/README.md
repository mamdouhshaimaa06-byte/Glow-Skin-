# GlowSkin Backend

باك اند تطبيق GlowSkin: 4 خدمات Flask + PostgreSQL.

| الفولدر | الخدمة | البورت | فيها |
|---|---|---|---|
| `auth_service/` | Auth | 5001 | التسجيل، تأكيد الإيميل، الدخول، Google، نسيت الباسورد، الـ profile، حذف الأكونت |
| `upload_service/` | Upload + Analysis | 5002 | رفع الصورة، فحص الجودة، التحليل (Hugging Face)، الـ history، الـ progress |
| `product_service/` | Products | 5003 | المنتجات، المكونات، التحذيرات، المفضلة |
| `routine_service/` | Routine | 5004 | توليد الروتين الصباحي والمسائي، علامة الخطوة، تقدم الروتين |

باقي الفولدرات:
- `database/` ← ملفات SQL. **اقري `database/README.md`** عشان تعرفي تشغّلي أنهي ملفات وبأي ترتيب.
- `postman/` ← اختبارات أوتوماتيك (Postman collection).
- `API.md` ← كل الـ endpoints وشكل الطلبات والردود (لفريق الـ Flutter).

---

## التشغيل لأول مرة (Windows)

### 1. الداتابيز
اتبعي `database/README.md` (الطريقة 1 هي الأسهل).

### 2. ملف `.env`
انسخي `.env.example` لملف جديد اسمه `.env` في نفس الفولدر، وعدّلي:
- `DATABASE_URL` ← باسورد PostgreSQL بتاعك.
- `SECRET_KEY` ← أي نص طويل عشوائي (لازم يبقى نفس القيمة لكل الخدمات، وهي بتاخده من الملف ده).
- `HF_TOKEN` ← token من huggingface.co/settings/tokens (نوع Read). من غيره الموديل بيوقف بسرعة.

⚠️ ملف `.env` فيه باسوردات: **ما يترفعش على GitHub** (الـ `.gitignore` بيمنعه).

### 3. المكتبات
من فولدر `backend`:
```
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt -r product_service/requirements.txt -r routine_service/requirements.txt
```

### 4. تشغيل الخدمات (4 terminals، وفي كل واحد `venv\Scripts\activate` الأول)
```
python auth_service/app.py
python upload_service/app.py
cd product_service  &&  python run.py
cd routine_service  &&  python run.py
```
اتأكدي إنهم شغالين: `http://localhost:5001/health` … `5004/health` ← لازم `"status": "ok"`.

---

## الاختبارات (Postman)
1. في `.env` ضيفي `DEV_SHOW_CODES=on` وشغّلي الـ Auth تاني (عشان الاختبار يقرا كود الإيميل من الرد).
2. Postman ← **Import** ← `postman/GlowSkin_Backend_Tests.postman_collection.json`.
3. حطي صورتين في فولدر الشغل بتاع Postman (Settings ← General ← Working directory):
   `face.jpg` (وش واضح) و `not_face.jpg` (من غير وش)، واختاريهم في طلبات التحليل الـ 3.
4. كليك يمين على الـ collection ← **Run collection**.

⚠️ `DEV_SHOW_CODES` للتجربة بس، **لازم يتشال على السيرفر الحقيقي**.

---

## مشاكل معروفة
| المشكلة | الحل |
|---|---|
| `503 model_quota_exceeded` في التحليل | الحد اليومي بتاع Hugging Face (ZeroGPU) خلص. حطي `HF_TOKEN`، أو غيّروا hardware الـ Space لـ CPU basic. |
| `ZoneInfoNotFoundError` | `pip install tzdata` جوه الـ venv. |
| `401` في المنتجات أو الروتين بس | لو فيه ملف `.env` جوه `product_service` أو `routine_service`، امسحيه: الخدمات بتاخد كل حاجة من `backend/.env`. |
| Postman: `No response` | اختاري **Desktop Agent** مش Cloud Agent (تحت على اليمين). |
