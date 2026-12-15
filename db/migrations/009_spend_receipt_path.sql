-- Device-local receipt image filename stored on spend rows.
-- Files live under the app documents directory; this column is only a relative name.
-- After applying, refresh the Neon Data API schema cache.

ALTER TABLE spend_transactions
  ADD COLUMN IF NOT EXISTS receipt_path text;
