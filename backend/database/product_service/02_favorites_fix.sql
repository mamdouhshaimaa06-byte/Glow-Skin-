DROP POLICY IF EXISTS "favorites select own" ON favorites;
DROP POLICY IF EXISTS "favorites insert own" ON favorites;
DROP POLICY IF EXISTS "favorites delete own" ON favorites;

ALTER TABLE favorites DROP CONSTRAINT IF EXISTS favorites_user_id_fkey;
ALTER TABLE favorites ALTER COLUMN user_id DROP DEFAULT;
ALTER TABLE favorites ALTER COLUMN user_id TYPE text USING user_id::text;