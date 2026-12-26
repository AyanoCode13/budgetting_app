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




-- ===== 011_premium_bank_sync.sql =====
-- Premium entitlement + open-banking connection/inbox schema.
-- After applying on production (and any other branch with Data API enabled),
-- refresh the Neon Data API schema cache:
--   Console → Postgres → Data API → Refresh schema cache
--   or: .\tool\refresh_neon_schema_cache.ps1
--
-- Clients (authenticated) can read their own premium status and bank rows.
-- Encrypted token columns are not granted to authenticated or anonymous.
-- Only a privileged role (table owner / app_backend) writes premium fields
-- and encrypted bank tokens.

-- ---------------------------------------------------------------------------
-- Privileged writer role. NOLOGIN: grant it to the Function's DB role later.
-- ---------------------------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_backend') THEN
    CREATE ROLE app_backend NOLOGIN;
  END IF;
EXCEPTION
  WHEN insufficient_privilege THEN
    RAISE NOTICE 'app_backend role not creatable; continuing with table owner writes';
  WHEN duplicate_object THEN
    NULL;
END
$$;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_backend') THEN
    GRANT app_backend TO CURRENT_USER;
  END IF;
EXCEPTION
  WHEN insufficient_privilege THEN
    RAISE NOTICE 'could not grant app_backend to current user';
  WHEN undefined_object THEN
    NULL;
END
$$;

-- ---------------------------------------------------------------------------
-- profiles: premium entitlement
-- ---------------------------------------------------------------------------
ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS premium_status text NOT NULL DEFAULT 'free';

ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS stripe_customer_id text;

ALTER TABLE profiles
  ADD COLUMN IF NOT EXISTS premium_until timestamptz;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'profiles_premium_status_check'
      AND conrelid = 'public.profiles'::regclass
  ) THEN
    ALTER TABLE profiles
      ADD CONSTRAINT profiles_premium_status_check
      CHECK (premium_status IN ('free', 'active', 'past_due', 'canceled', 'trialing'));
  END IF;
END
$$;

CREATE UNIQUE INDEX IF NOT EXISTS profiles_stripe_customer_id_uidx
  ON profiles (stripe_customer_id)
  WHERE stripe_customer_id IS NOT NULL;

COMMENT ON COLUMN profiles.premium_status IS
  'Premium entitlement. Readable by the owning client; writable only by a privileged role.';
COMMENT ON COLUMN profiles.stripe_customer_id IS
  'Stripe customer id. Readable by the owning client; writable only by a privileged role.';
COMMENT ON COLUMN profiles.premium_until IS
  'Premium access expiry. Readable by the owning client; writable only by a privileged role.';

-- Table-level INSERT/UPDATE would let clients set premium columns. Keep SELECT
-- (and DELETE) so existing profile reads/upserts still work via column grants.
REVOKE INSERT, UPDATE ON TABLE profiles FROM authenticated;
REVOKE INSERT, UPDATE ON TABLE profiles FROM anonymous;

GRANT SELECT ON TABLE profiles TO authenticated;
GRANT INSERT (id, display_name, categories_seeded) ON TABLE profiles TO authenticated;
GRANT UPDATE (display_name, categories_seeded) ON TABLE profiles TO authenticated;

CREATE OR REPLACE FUNCTION public.protect_profile_premium_columns()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF current_user IN ('authenticated', 'anonymous') THEN
    IF TG_OP = 'INSERT' THEN
      IF NEW.premium_status IS DISTINCT FROM 'free'
         OR NEW.stripe_customer_id IS NOT NULL
         OR NEW.premium_until IS NOT NULL THEN
        RAISE EXCEPTION 'premium fields are writable only by a privileged role'
          USING ERRCODE = '42501';
      END IF;
    ELSIF TG_OP = 'UPDATE' THEN
      IF NEW.premium_status IS DISTINCT FROM OLD.premium_status
         OR NEW.stripe_customer_id IS DISTINCT FROM OLD.stripe_customer_id
         OR NEW.premium_until IS DISTINCT FROM OLD.premium_until THEN
        RAISE EXCEPTION 'premium fields are writable only by a privileged role'
          USING ERRCODE = '42501';
      END IF;
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.protect_profile_premium_columns() FROM PUBLIC, anonymous, authenticated;

DROP TRIGGER IF EXISTS profiles_protect_premium_columns ON profiles;
CREATE TRIGGER profiles_protect_premium_columns
  BEFORE INSERT OR UPDATE ON profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.protect_profile_premium_columns();

DROP POLICY IF EXISTS profiles_backend ON profiles;
DROP POLICY IF EXISTS categories_backend_select ON categories;
DROP POLICY IF EXISTS spend_transactions_backend_select ON spend_transactions;
DROP POLICY IF EXISTS spend_transactions_backend_insert ON spend_transactions;

-- ---------------------------------------------------------------------------
-- bank_connections
-- Tokens are stored encrypted and omitted from authenticated grants.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bank_connections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  provider text NOT NULL DEFAULT 'gocardless',
  provider_requisition_id text,
  institution_id text NOT NULL,
  institution_name text,
  country text NOT NULL DEFAULT 'RO',
  status text NOT NULL DEFAULT 'created'
    CHECK (status IN ('created', 'linked', 'expired', 'revoked', 'error')),
  consent_expires_at timestamptz,
  access_token_encrypted text,
  refresh_token_encrypted text,
  token_expires_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT bank_connections_institution_not_blank
    CHECK (length(trim(institution_id)) > 0),
  CONSTRAINT bank_connections_id_user_id_key UNIQUE (id, user_id)
);

CREATE INDEX IF NOT EXISTS bank_connections_user_id_idx
  ON bank_connections (user_id);
CREATE UNIQUE INDEX IF NOT EXISTS bank_connections_provider_requisition_uidx
  ON bank_connections (provider, provider_requisition_id)
  WHERE provider_requisition_id IS NOT NULL;

COMMENT ON COLUMN bank_connections.access_token_encrypted IS
  'Provider access token ciphertext. Not granted to authenticated or anonymous.';
COMMENT ON COLUMN bank_connections.refresh_token_encrypted IS
  'Provider refresh token ciphertext. Not granted to authenticated or anonymous.';

-- ---------------------------------------------------------------------------
-- bank_accounts
-- Account-scoped token ciphertext, if a provider issues one, stays off Data API.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bank_accounts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  connection_id uuid NOT NULL,
  provider_account_id text NOT NULL,
  name text,
  iban_last4 text,
  currency text,
  status text NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'expired', 'revoked', 'error')),
  access_token_encrypted text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT bank_accounts_provider_account_not_blank
    CHECK (length(trim(provider_account_id)) > 0),
  CONSTRAINT bank_accounts_iban_last4_len
    CHECK (iban_last4 IS NULL OR iban_last4 ~ '^[0-9]{4}$'),
  CONSTRAINT bank_accounts_connection_user_fk
    FOREIGN KEY (connection_id, user_id)
    REFERENCES bank_connections (id, user_id)
    ON DELETE CASCADE,
  CONSTRAINT bank_accounts_id_user_id_key UNIQUE (id, user_id),
  CONSTRAINT bank_accounts_provider_account_uidx
    UNIQUE (user_id, provider_account_id)
);

CREATE INDEX IF NOT EXISTS bank_accounts_user_id_idx
  ON bank_accounts (user_id);
CREATE INDEX IF NOT EXISTS bank_accounts_connection_id_idx
  ON bank_accounts (connection_id);

COMMENT ON COLUMN bank_accounts.access_token_encrypted IS
  'Optional account-scoped token ciphertext. Not granted to authenticated or anonymous.';

-- ---------------------------------------------------------------------------
-- bank_transactions (import inbox; not actual spend until confirmed)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bank_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL DEFAULT auth.user_id(),
  account_id uuid NOT NULL,
  provider_transaction_id text NOT NULL,
  amount numeric(12, 2) NOT NULL,
  currency text NOT NULL,
  booked_on date NOT NULL,
  merchant text,
  description text,
  category_id uuid REFERENCES categories (id) ON DELETE SET NULL,
  confidence numeric(4, 3)
    CHECK (confidence IS NULL OR (confidence >= 0 AND confidence <= 1)),
  review_status text NOT NULL DEFAULT 'pending'
    CHECK (review_status IN ('pending', 'confirmed', 'ignored')),
  spend_transaction_id uuid REFERENCES spend_transactions (id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT bank_transactions_provider_txn_not_blank
    CHECK (length(trim(provider_transaction_id)) > 0),
  CONSTRAINT bank_transactions_currency_not_blank
    CHECK (length(trim(currency)) > 0),
  CONSTRAINT bank_transactions_account_user_fk
    FOREIGN KEY (account_id, user_id)
    REFERENCES bank_accounts (id, user_id)
    ON DELETE CASCADE,
  CONSTRAINT bank_transactions_provider_txn_uidx
    UNIQUE (provider_transaction_id)
);

CREATE INDEX IF NOT EXISTS bank_transactions_user_id_idx
  ON bank_transactions (user_id);
CREATE INDEX IF NOT EXISTS bank_transactions_account_id_idx
  ON bank_transactions (account_id);
CREATE INDEX IF NOT EXISTS bank_transactions_review_status_idx
  ON bank_transactions (user_id, review_status);
CREATE INDEX IF NOT EXISTS bank_transactions_booked_on_idx
  ON bank_transactions (user_id, booked_on);
CREATE INDEX IF NOT EXISTS bank_transactions_category_id_idx
  ON bank_transactions (category_id);

COMMENT ON COLUMN bank_transactions.category_id IS
  'Suggested expense category from the server-side categorizer. Null until suggested.';
COMMENT ON COLUMN bank_transactions.confidence IS
  'Categorizer confidence in [0, 1].';
COMMENT ON COLUMN bank_transactions.review_status IS
  'pending until the user confirms (creates spend) or ignores the import.';
COMMENT ON COLUMN bank_transactions.provider_transaction_id IS
  'Provider transaction id. Unique so resync is idempotent.';
COMMENT ON COLUMN bank_transactions.amount IS
  'Signed provider amount. Debits are confirmed into spend; credits stay in the inbox for v1.';

-- ---------------------------------------------------------------------------
-- RLS: users read only their own rows. Clients cannot write bank tables.
-- Token tables/columns stay inaccessible without grants.
-- ---------------------------------------------------------------------------
ALTER TABLE bank_connections ENABLE ROW LEVEL SECURITY;
ALTER TABLE bank_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE bank_transactions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS bank_connections_own_select ON bank_connections;
CREATE POLICY bank_connections_own_select ON bank_connections
  FOR SELECT TO authenticated
  USING (user_id = auth.user_id());

DROP POLICY IF EXISTS bank_accounts_own_select ON bank_accounts;
CREATE POLICY bank_accounts_own_select ON bank_accounts
  FOR SELECT TO authenticated
  USING (user_id = auth.user_id());

DROP POLICY IF EXISTS bank_transactions_own_select ON bank_transactions;
CREATE POLICY bank_transactions_own_select ON bank_transactions
  FOR SELECT TO authenticated
  USING (user_id = auth.user_id());

DROP POLICY IF EXISTS bank_connections_backend ON bank_connections;
DROP POLICY IF EXISTS bank_accounts_backend ON bank_accounts;
DROP POLICY IF EXISTS bank_transactions_backend ON bank_transactions;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_backend') THEN
    CREATE POLICY profiles_backend ON profiles
      FOR ALL TO app_backend
      USING (true)
      WITH CHECK (true);
    CREATE POLICY bank_connections_backend ON bank_connections
      FOR ALL TO app_backend
      USING (true)
      WITH CHECK (true);
    CREATE POLICY bank_accounts_backend ON bank_accounts
      FOR ALL TO app_backend
      USING (true)
      WITH CHECK (true);
    CREATE POLICY bank_transactions_backend ON bank_transactions
      FOR ALL TO app_backend
      USING (true)
      WITH CHECK (true);
    CREATE POLICY categories_backend_select ON categories
      FOR SELECT TO app_backend
      USING (true);
    CREATE POLICY spend_transactions_backend_select ON spend_transactions
      FOR SELECT TO app_backend
      USING (true);
    CREATE POLICY spend_transactions_backend_insert ON spend_transactions
      FOR INSERT TO app_backend
      WITH CHECK (true);
  END IF;
END
$$;

-- Default privileges grant ALL on new public tables to authenticated + anonymous.
REVOKE ALL ON TABLE bank_connections FROM PUBLIC, anonymous, authenticated;
REVOKE ALL ON TABLE bank_accounts FROM PUBLIC, anonymous, authenticated;
REVOKE ALL ON TABLE bank_transactions FROM PUBLIC, anonymous, authenticated;

-- Safe columns only. Token ciphertext stays off Data API grants.
-- Clients must list these columns; SELECT * fails without table-level SELECT.
GRANT SELECT (
  id,
  user_id,
  provider,
  provider_requisition_id,
  institution_id,
  institution_name,
  country,
  status,
  consent_expires_at,
  token_expires_at,
  created_at,
  updated_at
) ON TABLE bank_connections TO authenticated;

GRANT SELECT (
  id,
  user_id,
  connection_id,
  provider_account_id,
  name,
  iban_last4,
  currency,
  status,
  created_at,
  updated_at
) ON TABLE bank_accounts TO authenticated;

GRANT SELECT ON TABLE bank_transactions TO authenticated;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_backend') THEN
    GRANT USAGE ON SCHEMA public TO app_backend;
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE bank_connections TO app_backend;
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE bank_accounts TO app_backend;
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE bank_transactions TO app_backend;
    GRANT SELECT, UPDATE ON TABLE profiles TO app_backend;
    GRANT SELECT ON TABLE categories TO app_backend;
    GRANT SELECT, INSERT ON TABLE spend_transactions TO app_backend;
  END IF;
END
$$;
