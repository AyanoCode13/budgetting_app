-- Income categories (Salary, Dividends, etc.) separate from expense categories.

CREATE TABLE IF NOT EXISTS income_categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  name text NOT NULL,
  sort_order int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT income_categories_name_not_blank CHECK (length(trim(name)) > 0)
);

CREATE INDEX IF NOT EXISTS income_categories_user_id_idx ON income_categories (user_id);

ALTER TABLE income_sources
  ADD COLUMN IF NOT EXISTS category_id uuid REFERENCES income_categories (id) ON DELETE RESTRICT;

CREATE INDEX IF NOT EXISTS income_sources_category_id_idx ON income_sources (category_id);

ALTER TABLE income_categories ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS income_categories_own ON income_categories;
CREATE POLICY income_categories_own ON income_categories
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

GRANT SELECT, INSERT, UPDATE, DELETE ON income_categories TO authenticated;
