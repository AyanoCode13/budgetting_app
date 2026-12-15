-- Actual spend log (vs planned expense templates).
-- After applying on production (and any other branch with Data API enabled),
-- refresh the Neon Data API schema cache or `spend_transactions` will 404/PGRST205:
--   Console → Postgres → Data API → Refresh schema cache
--   or: .\tool\refresh_neon_schema_cache.ps1

CREATE TABLE IF NOT EXISTS spend_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  category_id uuid NOT NULL REFERENCES categories (id),
  expense_id uuid REFERENCES expenses (id) ON DELETE SET NULL,
  amount numeric(12, 2) NOT NULL CHECK (amount >= 0),
  spent_on date NOT NULL,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS spend_transactions_user_id_idx
  ON spend_transactions (user_id);
CREATE INDEX IF NOT EXISTS spend_transactions_spent_on_idx
  ON spend_transactions (user_id, spent_on);
CREATE INDEX IF NOT EXISTS spend_transactions_category_id_idx
  ON spend_transactions (category_id);
CREATE INDEX IF NOT EXISTS spend_transactions_expense_id_idx
  ON spend_transactions (expense_id);

ALTER TABLE spend_transactions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS spend_transactions_own ON spend_transactions;
CREATE POLICY spend_transactions_own ON spend_transactions
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

GRANT SELECT, INSERT, UPDATE, DELETE ON spend_transactions TO authenticated;
