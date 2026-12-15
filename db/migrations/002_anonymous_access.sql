-- Allow the app to use Neon Data API without login (anonymous role).
-- Personal single-user mode: all rows use user_id / profile id = 'local'.

GRANT USAGE ON SCHEMA public TO anonymous;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO anonymous;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO anonymous;

DROP POLICY IF EXISTS profiles_anonymous ON profiles;
CREATE POLICY profiles_anonymous ON profiles
  FOR ALL TO anonymous
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS income_sources_anonymous ON income_sources;
CREATE POLICY income_sources_anonymous ON income_sources
  FOR ALL TO anonymous
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS categories_anonymous ON categories;
CREATE POLICY categories_anonymous ON categories
  FOR ALL TO anonymous
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS expenses_anonymous ON expenses;
CREATE POLICY expenses_anonymous ON expenses
  FOR ALL TO anonymous
  USING (true)
  WITH CHECK (true);
