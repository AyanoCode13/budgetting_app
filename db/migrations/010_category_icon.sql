-- User-chosen category icons. Null keeps the name-based fallback in the app.

ALTER TABLE categories
  ADD COLUMN IF NOT EXISTS icon_key text;

COMMENT ON COLUMN categories.icon_key IS
  'Optional icon catalog key selected by the user.';
