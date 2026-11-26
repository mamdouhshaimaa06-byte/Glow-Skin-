-- يضيف عمود use_time (وقت استخدام المنتج) ويملّيه بقيم مقترحة.
-- شغّليه مرة واحدة في Supabase SQL Editor (بعد product_supabase.sql و 02_favorites_fix.sql).
-- راجعي القيم مع حد متخصص قبل النشر.

ALTER TABLE products
    ADD COLUMN IF NOT EXISTS use_time text NOT NULL DEFAULT 'both';

ALTER TABLE products DROP CONSTRAINT IF EXISTS products_use_time_check;
ALTER TABLE products
    ADD CONSTRAINT products_use_time_check CHECK (use_time IN ('morning', 'evening', 'both'));

-- الافتراضي: كل المنتجات صباح ومساء
UPDATE products SET use_time = 'both';

-- واقي الشمس: صباح بس
UPDATE products SET use_time = 'morning' WHERE step = 'protect';

-- سيروم فيتامين C: صباح
UPDATE products SET use_time = 'morning' WHERE id = 11;   -- Dermaelle Advanced Vitamin C 15% Serum

-- غسول الريتينول: مساء
UPDATE products SET use_time = 'evening' WHERE id = 4;    -- Bobana Face Wash Retinol

-- للتأكد من النتيجة:
SELECT use_time, count(*) FROM products GROUP BY use_time ORDER BY use_time;
