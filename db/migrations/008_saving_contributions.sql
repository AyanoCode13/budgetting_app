-- Logged contributions toward saving goals (progress vs target).

CREATE TABLE IF NOT EXISTS saving_contributions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  goal_id uuid NOT NULL REFERENCES saving_goals (id) ON DELETE CASCADE,
  amount numeric(12, 2) NOT NULL CHECK (amount >= 0),
  contributed_on date NOT NULL,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS saving_contributions_user_id_idx
  ON saving_contributions (user_id);
CREATE INDEX IF NOT EXISTS saving_contributions_goal_id_idx
  ON saving_contributions (goal_id);
CREATE INDEX IF NOT EXISTS saving_contributions_contributed_on_idx
  ON saving_contributions (user_id, contributed_on);

ALTER TABLE saving_contributions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS saving_contributions_own ON saving_contributions;
CREATE POLICY saving_contributions_own ON saving_contributions
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

GRANT SELECT, INSERT, UPDATE, DELETE ON saving_contributions TO authenticated;
