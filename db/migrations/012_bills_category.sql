-- Add a Bills main category for accounts that already have categories.
-- New accounts receive Bills from the app seed. Safe to run more than once.

INSERT INTO categories (user_id, name, sort_order, icon_key)
SELECT
  c.user_id,
  'Bills',
  COALESCE(MAX(c.sort_order) FILTER (WHERE c.parent_id IS NULL), -1) + 1,
  'bills'
FROM categories c
WHERE NOT EXISTS (
  SELECT 1
  FROM categories b
  WHERE b.user_id = c.user_id
    AND b.parent_id IS NULL
    AND lower(trim(b.name)) = 'bills'
)
GROUP BY c.user_id;
