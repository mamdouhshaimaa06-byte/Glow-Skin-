-- لو عندك داتابيز glowskin قديمة (فيها users من قبل): شغّلي الملف ده بدل local/01،
-- وبعده كمّلي local/02 و 03 و 04 عادي.
-- بيضيف أعمدة الـ profile والموافقة على الـ privacy policy لجدول users. آمن لو اتشغّل أكتر من مرة.
-- (db.create_all() مش بيضيف أعمدة لجدول موجود، عشان كده الملف ده لازم)

ALTER TABLE users ALTER COLUMN password_hash DROP NOT NULL;   -- Google sign-in

ALTER TABLE users ADD COLUMN IF NOT EXISTS consent_accepted boolean NOT NULL DEFAULT false;
ALTER TABLE users ADD COLUMN IF NOT EXISTS consent_at       timestamptz;
ALTER TABLE users ADD COLUMN IF NOT EXISTS skin_goals       jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE users ADD COLUMN IF NOT EXISTS current_products jsonb NOT NULL DEFAULT '[]'::jsonb;

-- قرار الفريق: مش هنخزّن الحساسية (تفاصيل طبية). لو كنتي شغّلتي النسخة القديمة من الملف ده، السطر ده بيشيل العمود.
ALTER TABLE users DROP COLUMN IF EXISTS allergies;

-- للتأكد:
SELECT column_name, data_type FROM information_schema.columns
WHERE table_name = 'users' ORDER BY ordinal_position;
