-- جدول تاريخ التحليلات (شغّليه مرة واحدة على داتا بيز glowskin من pgAdmin)
-- لازم جدول photos يكون موجود.

CREATE TABLE IF NOT EXISTS analyses (
    id          SERIAL PRIMARY KEY,
    user_id     INTEGER NOT NULL,
    photo_id    INTEGER REFERENCES photos(id) ON DELETE SET NULL,
    skin_type   VARCHAR(30) NOT NULL,
    confidence  DOUBLE PRECISION,
    concerns    JSONB NOT NULL DEFAULT '[]',
    skin_score  INTEGER NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_analyses_user ON analyses(user_id);
CREATE INDEX IF NOT EXISTS idx_analyses_created ON analyses(created_at);
