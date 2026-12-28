-- Optional savings goal for a planned expense, e.g. PC → 12000.
-- After applying, refresh the Neon Data API schema cache.

ALTER TABLE expenses
  ADD COLUMN IF NOT EXISTS goal_amount numeric(12, 2)
  CHECK (goal_amount IS NULL OR goal_amount > 0);

COMMENT ON COLUMN expenses.goal_amount IS
  'Optional savings target. Progress is logged spend linked to this expense.';
