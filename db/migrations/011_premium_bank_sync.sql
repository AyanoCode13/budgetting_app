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
