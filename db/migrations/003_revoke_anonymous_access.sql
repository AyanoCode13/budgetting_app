-- Restore authenticated-only access after re-enabling Neon Auth.
-- Keeps schema; removes open anonymous policies from 002_anonymous_access.sql.

DROP POLICY IF EXISTS profiles_anonymous ON profiles;
DROP POLICY IF EXISTS income_sources_anonymous ON income_sources;
DROP POLICY IF EXISTS categories_anonymous ON categories;
DROP POLICY IF EXISTS expenses_anonymous ON expenses;

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anonymous;
