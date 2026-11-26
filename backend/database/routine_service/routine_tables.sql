-- جداول Routine Service (شغّليه مرة واحدة في Supabase SQL Editor)

CREATE TABLE routines (
    id         BIGSERIAL PRIMARY KEY,
    user_id    TEXT NOT NULL,
    period     TEXT NOT NULL CHECK (period IN ('morning', 'evening')),
    skin_type  TEXT,
    concerns   TEXT[] NOT NULL DEFAULT '{}',
    is_saved   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (user_id, period)
);

CREATE TABLE routine_steps (
    id         BIGSERIAL PRIMARY KEY,
    routine_id BIGINT NOT NULL REFERENCES routines(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL,
    step_type  TEXT NOT NULL CHECK (step_type IN ('cleanse', 'treat', 'moisturize', 'protect')),
    step_order INTEGER NOT NULL,
    UNIQUE (routine_id, step_order)
);

CREATE TABLE step_completions (
    id              BIGSERIAL PRIMARY KEY,
    routine_step_id BIGINT NOT NULL REFERENCES routine_steps(id) ON DELETE CASCADE,
    completed_on    DATE NOT NULL,
    UNIQUE (routine_step_id, completed_on)
);

CREATE INDEX idx_routines_user ON routines(user_id);
CREATE INDEX idx_steps_routine ON routine_steps(routine_id);

ALTER TABLE routines ENABLE ROW LEVEL SECURITY;
ALTER TABLE routine_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE step_completions ENABLE ROW LEVEL SECURITY;
