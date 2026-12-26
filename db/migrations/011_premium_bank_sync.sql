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
