-- Monthly budget caps on categories (top-level in the app UI).
-- Unspent amounts roll into the next month in app logic (no stored ledger).

ALTER TABLE categories
  ADD COLUMN IF NOT EXISTS monthly_budget numeric(12, 2)
  CHECK (monthly_budget IS NULL OR monthly_budget >= 0);

COMMENT ON COLUMN categories.monthly_budget IS
  'Recurring monthly budget cap. NULL = no budget. Rollover is computed in the app.';
