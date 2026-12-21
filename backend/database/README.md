# Database – أنهي ملفات أشغّلها؟

كل الخدمات الأربعة شغالة على داتابيز PostgreSQL واحدة اسمها **`glowskin`** على الجهاز.
الملفات بتتشغّل من pgAdmin: كليك يمين على `glowskin` ← **Query Tool** ← افتحي الملف (Ctrl+O) ← **Run** (F5).

---

## أول مرة (داتابيز جديدة) ← فولدر `local/`

1. في pgAdmin اعملي داتابيز فاضية اسمها `glowskin`.
2. شغّلي عليها الملفات دي **بالترتيب**:

| # | الملف | بيعمل إيه |
|---|---|---|
| 1 | `local/01_users_photos_otps.sql` | جداول المستخدمين وأكواد الإيميل والصور |
| 2 | `local/02_analyses.sql` | جدول تاريخ التحليلات |
| 3 | `local/03_products_and_routine_tables.sql` | جداول المنتجات والمفضلة والروتين |
| 4 | `local/04_products_data.sql` | بيحمّل الـ 40 منتج والمكونات والتحذيرات |

آخر ملف المفروض يطلّع `40` و `26` (40 منتج، 26 منهم ليهم تحذير).

---

## عندك داتابيز `glowskin` قديمة فيها مستخدمين ← `local_upgrade_from_old_db/`

ما تشغّليش `local/01` (هيطلّع error إن الجداول موجودة). بداله:

| # | الملف |
|---|---|
| 1 | `local_upgrade_from_old_db/01_add_profile_and_consent_columns.sql` |
| 2 | `local/02_analyses.sql` |
| 3 | `local/03_products_and_routine_tables.sql` |
| 4 | `local/04_products_data.sql` |

كل الملفات دي آمنة لو اتشغّلت أكتر من مرة، والبيانات القديمة بتفضل زي ما هي.

---

## تعديل المنتجات أو التحذيرات ← `products_source/`

- `products.xlsx` هو المصدر الأساسي للمنتجات والمكونات والتحذيرات.
- بعد أي تعديل فيه، من فولدر `backend`:
  ```
  pip install openpyxl
  python database/products_source/xlsx_to_sql.py
  ```
  هيكتب `local/04_products_data.sql` من جديد، وبيوقف ويقولك لو فيه غلط في الشيت
  (مثلًا تحذير مكتوب بلغة واحدة بس).
- بعدها شغّلي `local/04_products_data.sql` تاني على `glowskin`.
