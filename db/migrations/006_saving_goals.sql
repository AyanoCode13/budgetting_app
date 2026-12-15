-- Periodic saving goals (subtracted from "left to spend" in app logic).

CREATE TABLE IF NOT EXISTS saving_goals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  name text NOT NULL,
  target_amount numeric(12, 2) CHECK (target_amount IS NULL OR target_amount >= 0),
  periodic_amount numeric(12, 2) NOT NULL CHECK (periodic_amount >= 0),
  cadence text NOT NULL CHECK (
    cadence IN ('weekly', 'biweekly', 'monthly', 'quarterly', 'yearly')
  ),
  target_date date,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT saving_goals_name_not_blank CHECK (length(trim(name)) > 0)
);

CREATE INDEX IF NOT EXISTS saving_goals_user_id_idx ON saving_goals (user_id);

ALTER TABLE saving_goals ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS saving_goals_own ON saving_goals;
CREATE POLICY saving_goals_own ON saving_goals
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

GRANT SELECT, INSERT, UPDATE, DELETE ON saving_goals TO authenticated;