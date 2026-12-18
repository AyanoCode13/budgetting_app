-- Budgeting app schema for Neon Postgres + Data API + Managed Auth
-- Apply in the Neon SQL Editor, then click "Refresh schema cache" on the Data API page.
-- Requires Data API with Managed Better Auth (or another JWT provider that sets sub + role).

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Data API owns the auth schema when enabled. Only install stubs when we can;
-- otherwise require the existing auth.user_id() from Data API / Managed Auth.
DO $$
BEGIN
  CREATE SCHEMA IF NOT EXISTS auth;
EXCEPTION
  WHEN insufficient_privilege THEN
    RAISE NOTICE 'auth schema not creatable (Data API owns it); continuing';
  WHEN OTHERS THEN
    RAISE NOTICE 'auth schema setup skipped: %', SQLERRM;
END
$$;

DO $$
BEGIN
  CREATE OR REPLACE FUNCTION auth.user_id()
  RETURNS text
  LANGUAGE sql
  STABLE
  AS $fn$
    SELECT COALESCE(
      NULLIF(current_setting('request.jwt.claim.sub', true), ''),
      NULLIF(current_setting('request.jwt.claims', true), '')::json ->> 'sub'
    );
  $fn$;
EXCEPTION
  WHEN insufficient_privilege THEN
    RAISE NOTICE 'auth.user_id() not replaceable; using Data API version';
  WHEN OTHERS THEN
    RAISE NOTICE 'auth.user_id() setup skipped: %', SQLERRM;
END
$$;

DO $$
BEGIN
  IF to_regprocedure('auth.user_id()') IS NULL THEN
    RAISE EXCEPTION
      'auth.user_id() is missing. Enable Neon Data API (or create auth.user_id) before migrating.';
  END IF;
END
$$;

-- Data API creates these roles when enabled; create stubs if missing.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    CREATE ROLE authenticated NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anonymous') THEN
    CREATE ROLE anonymous NOLOGIN;
  END IF;
EXCEPTION
  WHEN insufficient_privilege THEN
    RAISE NOTICE 'authenticated/anonymous roles not creatable; continuing';
END
$$;

-- Profiles mirror neon_auth.user ids (text/uuid string in JWT sub).
CREATE TABLE IF NOT EXISTS profiles (
  id text PRIMARY KEY DEFAULT auth.user_id(),
  display_name text,
  categories_seeded boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS income_sources (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  name text NOT NULL,
  amount numeric(12, 2) NOT NULL CHECK (amount >= 0),
  cadence text NOT NULL CHECK (
    cadence IN ('weekly', 'biweekly', 'monthly', 'quarterly', 'yearly', 'one_time')
  ),
  starts_on date,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  parent_id uuid REFERENCES categories (id) ON DELETE CASCADE,
  name text NOT NULL,
  sort_order int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT categories_name_not_blank CHECK (length(trim(name)) > 0)
);

CREATE TABLE IF NOT EXISTS expenses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  category_id uuid NOT NULL REFERENCES categories (id) ON DELETE RESTRICT,
  name text NOT NULL,
  amount numeric(12, 2) NOT NULL CHECK (amount >= 0),
  cadence text NOT NULL CHECK (
    cadence IN ('weekly', 'biweekly', 'monthly', 'quarterly', 'yearly', 'one_time')
  ),
  occurs_on date,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT expenses_name_not_blank CHECK (length(trim(name)) > 0),
  CONSTRAINT expenses_one_time_has_date CHECK (
    cadence <> 'one_time' OR occurs_on IS NOT NULL
  )
);

CREATE INDEX IF NOT EXISTS income_sources_user_id_idx ON income_sources (user_id);
CREATE INDEX IF NOT EXISTS categories_user_id_idx ON categories (user_id);
CREATE INDEX IF NOT EXISTS categories_parent_id_idx ON categories (parent_id);
CREATE INDEX IF NOT EXISTS expenses_user_id_idx ON expenses (user_id);
CREATE INDEX IF NOT EXISTS expenses_category_id_idx ON expenses (category_id);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE income_sources ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS profiles_own ON profiles;
CREATE POLICY profiles_own ON profiles
  FOR ALL TO authenticated
  USING (id = auth.user_id())
  WITH CHECK (id = auth.user_id());

DROP POLICY IF EXISTS income_sources_own ON income_sources;
CREATE POLICY income_sources_own ON income_sources
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

DROP POLICY IF EXISTS categories_own ON categories;
CREATE POLICY categories_own ON categories
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

DROP POLICY IF EXISTS expenses_own ON expenses;
CREATE POLICY expenses_own ON expenses
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO authenticated;
