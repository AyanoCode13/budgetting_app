-- Time-sensitive expense reminders (local notifications + in-app due soon).

ALTER TABLE expenses
  ADD COLUMN IF NOT EXISTS time_sensitive boolean NOT NULL DEFAULT false;

ALTER TABLE expenses
  ADD COLUMN IF NOT EXISTS notify_days_before int
  CHECK (notify_days_before IS NULL OR notify_days_before >= 0);

ALTER TABLE expenses
  ADD COLUMN IF NOT EXISTS due_day int
  CHECK (due_day IS NULL OR (due_day >= 1 AND due_day <= 28));

COMMENT ON COLUMN expenses.time_sensitive IS
  'When true, schedule a local reminder notify_days_before the next due date.';
COMMENT ON COLUMN expenses.notify_days_before IS
  'Days before due date to notify (0 = day of). Required when time_sensitive.';
COMMENT ON COLUMN expenses.due_day IS
  'Day of month (1-28) for monthly/quarterly/yearly due dates.';
