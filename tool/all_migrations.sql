-- Combined migrations for Neon SQL Editor
-- After running: Neon Console → Data API → Refresh schema cache

-- ===== 001_init.sql =====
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


-- ===== 002_anonymous_access.sql =====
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


-- ===== 003_revoke_anonymous_access.sql =====
-- Restore authenticated-only access after re-enabling Neon Auth.
-- Keeps schema; removes open anonymous policies from 002_anonymous_access.sql.

DROP POLICY IF EXISTS profiles_anonymous ON profiles;
DROP POLICY IF EXISTS income_sources_anonymous ON income_sources;
DROP POLICY IF EXISTS categories_anonymous ON categories;
DROP POLICY IF EXISTS expenses_anonymous ON expenses;

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anonymous;


-- ===== 004_category_budgets.sql =====
-- Monthly budget caps on categories (top-level in the app UI).
-- Unspent amounts roll into the next month in app logic (no stored ledger).

ALTER TABLE categories
  ADD COLUMN IF NOT EXISTS monthly_budget numeric(12, 2)
  CHECK (monthly_budget IS NULL OR monthly_budget >= 0);

COMMENT ON COLUMN categories.monthly_budget IS
  'Recurring monthly budget cap. NULL = no budget. Rollover is computed in the app.';


-- ===== 005_expense_reminders.sql =====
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


-- ===== 006_income_categories.sql =====
-- Income categories (Salary, Dividends, etc.) separate from expense categories.

CREATE TABLE IF NOT EXISTS income_categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  name text NOT NULL,
  sort_order int NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT income_categories_name_not_blank CHECK (length(trim(name)) > 0)
);

CREATE INDEX IF NOT EXISTS income_categories_user_id_idx ON income_categories (user_id);

ALTER TABLE income_sources
  ADD COLUMN IF NOT EXISTS category_id uuid REFERENCES income_categories (id) ON DELETE RESTRICT;

CREATE INDEX IF NOT EXISTS income_sources_category_id_idx ON income_sources (category_id);

ALTER TABLE income_categories ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS income_categories_own ON income_categories;
CREATE POLICY income_categories_own ON income_categories
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

GRANT SELECT, INSERT, UPDATE, DELETE ON income_categories TO authenticated;


-- ===== 006_saving_goals.sql =====
-- Periodic saving goals (subtracted from "left to spend" in app logic).

CREATE TABLE IF NOT EXISTS saving_goals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  name text NOT NULL,
  target_amount numeric(12, 2) CHECK (target_amount IS NULL OR target_amount >= 0),
  periodic_amount numeric(12, 2) NOT NULL CHECK (periodic_amount >= 0),
  cadence text NOT NULL CHECK (
    cadence IN ('weekly', 'biweekly', 'monthly', 'quarterly', 'yearly')
  ),
  target_date date,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT saving_goals_name_not_blank CHECK (length(trim(name)) > 0)
);

CREATE INDEX IF NOT EXISTS saving_goals_user_id_idx ON saving_goals (user_id);

ALTER TABLE saving_goals ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS saving_goals_own ON saving_goals;
CREATE POLICY saving_goals_own ON saving_goals
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

GRANT SELECT, INSERT, UPDATE, DELETE ON saving_goals TO authenticated;

-- ===== 007_spend_transactions.sql =====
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


-- ===== 008_saving_contributions.sql =====
-- Logged contributions toward saving goals (progress vs target).

CREATE TABLE IF NOT EXISTS saving_contributions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  goal_id uuid NOT NULL REFERENCES saving_goals (id) ON DELETE CASCADE,
  amount numeric(12, 2) NOT NULL CHECK (amount >= 0),
  contributed_on date NOT NULL,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS saving_contributions_user_id_idx
  ON saving_contributions (user_id);
CREATE INDEX IF NOT EXISTS saving_contributions_goal_id_idx
  ON saving_contributions (goal_id);
CREATE INDEX IF NOT EXISTS saving_contributions_contributed_on_idx
  ON saving_contributions (user_id, contributed_on);

ALTER TABLE saving_contributions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS saving_contributions_own ON saving_contributions;
CREATE POLICY saving_contributions_own ON saving_contributions
  FOR ALL TO authenticated
  USING (user_id = auth.user_id())
  WITH CHECK (user_id = auth.user_id());

GRANT SELECT, INSERT, UPDATE, DELETE ON saving_contributions TO authenticated;


-- ===== 009_spend_receipt_path.sql =====
-- Device-local receipt image filename stored on spend rows.
-- Files live under the app documents directory; this column is only a relative name.
-- After applying, refresh the Neon Data API schema cache.

ALTER TABLE spend_transactions
  ADD COLUMN IF NOT EXISTS receipt_path text;

-- ===== 010_category_icon.sql =====
-- User-chosen category icons. Null keeps the name-based fallback in the app.

ALTER TABLE categories
  ADD COLUMN IF NOT EXISTS icon_key text;

COMMENT ON COLUMN categories.icon_key IS
  'Optional icon catalog key selected by the user.';

-- ===== 011_premium_bank_sync.sql =====
-- Premium entitlement, bank connections, and imported transaction inbox.
-- After applying, refresh the Neon Data API schema cache.
-- Secrets (requisition ids, Stripe ids used only by the Function) stay off authenticated grants.

ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS premium_status text NOT NULL DEFAULT 'free';

ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS stripe_customer_id text;

ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS premium_until timestamptz;

ALTER TABLE profiles
  DROP CONSTRAINT IF EXISTS profiles_premium_status_check;

ALTER TABLE profiles
  ADD CONSTRAINT profiles_premium_status_check
  CHECK (premium_status IN ('free', 'active', 'past_due', 'canceled'));

REVOKE UPDATE ON profiles FROM authenticated;
GRANT UPDATE (id, display_name, categories_seeded) ON profiles TO authenticated;

CREATE TABLE IF NOT EXISTS bank_connections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  institution_id text NOT NULL,
  institution_name text,
  status text NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'linked', 'expired', 'error')),
  consent_expires_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bank_connection_secrets (
  connection_id uuid PRIMARY KEY REFERENCES bank_connections (id) ON DELETE CASCADE,
  user_id text NOT NULL,
  requisition_id text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bank_accounts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  connection_id uuid NOT NULL REFERENCES bank_connections (id) ON DELETE CASCADE,
  provider_account_id text NOT NULL,
  name text,
  iban_last4 text,
  currency text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, provider_account_id)
);

CREATE TABLE IF NOT EXISTS bank_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  account_id uuid NOT NULL REFERENCES bank_accounts (id) ON DELETE CASCADE,
  provider_transaction_id text NOT NULL,
  amount numeric(12, 2) NOT NULL,
  currency text,
  booked_on date NOT NULL,
  merchant text,
  description text,
  direction text NOT NULL CHECK (direction IN ('debit', 'credit')),
  suggested_category_id uuid REFERENCES categories (id) ON DELETE SET NULL,
  confidence numeric(4, 3),
  review_status text NOT NULL DEFAULT 'pending'
    CHECK (review_status IN ('pending', 'confirmed', 'ignored')),
  spend_transaction_id uuid REFERENCES spend_transactions (id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, provider_transaction_id)
);

CREATE INDEX IF NOT EXISTS bank_connections_user_id_idx
  ON bank_connections (user_id);
CREATE INDEX IF NOT EXISTS bank_accounts_user_id_idx
  ON bank_accounts (user_id);
CREATE INDEX IF NOT EXISTS bank_accounts_connection_id_idx
  ON bank_accounts (connection_id);
CREATE INDEX IF NOT EXISTS bank_transactions_user_id_idx
  ON bank_transactions (user_id);
CREATE INDEX IF NOT EXISTS bank_transactions_review_idx
  ON bank_transactions (user_id, review_status, booked_on DESC);

ALTER TABLE bank_connections ENABLE ROW LEVEL SECURITY;
ALTER TABLE bank_connection_secrets ENABLE ROW LEVEL SECURITY;
ALTER TABLE bank_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE bank_transactions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS bank_connections_own ON bank_connections;
CREATE POLICY bank_connections_own ON bank_connections
  FOR SELECT TO authenticated
  USING (user_id = auth.user_id());

DROP POLICY IF EXISTS bank_accounts_own ON bank_accounts;
CREATE POLICY bank_accounts_own ON bank_accounts
  FOR SELECT TO authenticated
  USING (user_id = auth.user_id());

DROP POLICY IF EXISTS bank_transactions_own ON bank_transactions;
CREATE POLICY bank_transactions_own ON bank_transactions
  FOR SELECT TO authenticated
  USING (user_id = auth.user_id());

REVOKE ALL ON bank_connections FROM authenticated;
REVOKE ALL ON bank_connection_secrets FROM authenticated;
REVOKE ALL ON bank_accounts FROM authenticated;
REVOKE ALL ON bank_transactions FROM authenticated;

GRANT SELECT ON bank_connections TO authenticated;
GRANT SELECT ON bank_accounts TO authenticated;
GRANT SELECT ON bank_transactions TO authenticated;

-- ===== 012_bills_category.sql =====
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




