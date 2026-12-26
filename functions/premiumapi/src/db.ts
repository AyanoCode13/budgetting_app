import { attachDatabasePool } from "@neon/functions";
import { Pool, type PoolClient, type QueryResultRow } from "pg";

let pool: Pool | undefined;

export function getPool(connectionString = process.env.DATABASE_URL): Pool {
  if (!connectionString) {
    throw new Error("DATABASE_URL is required");
  }
  if (!pool) {
    pool = new Pool({ connectionString, max: 5 });
    attachDatabasePool(pool);
  }
  return pool;
}

export async function query<T extends QueryResultRow>(
  text: string,
  params: unknown[] = [],
): Promise<T[]> {
  const result = await getPool().query<T>(text, params);
  return result.rows;
}

export async function withTransaction<T>(fn: (client: PoolClient) => Promise<T>): Promise<T> {
  const client = await getPool().connect();
  try {
    await client.query("BEGIN");
    const result = await fn(client);
    await client.query("COMMIT");
    return result;
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}

export type ProfileRow = {
  id: string;
  premium_status: string;
  stripe_customer_id: string | null;
  premium_until: Date | string | null;
};

export type BankConnectionRow = {
  id: string;
  user_id: string;
  institution_id: string;
  institution_name: string | null;
  provider_requisition_id: string | null;
  country: string;
  status: string;
  consent_expires_at: Date | string | null;
  access_token_encrypted: string | null;
  refresh_token_encrypted: string | null;
};

export type BankAccountRow = {
  id: string;
  user_id: string;
  connection_id: string;
  provider_account_id: string;
  iban_last4: string | null;
  name: string | null;
  currency: string | null;
  status: string;
};

export type BankTransactionRow = {
  id: string;
  user_id: string;
  account_id: string;
  provider_transaction_id: string;
  amount: string | number;
  currency: string;
  booked_on: string;
  merchant: string | null;
  description: string | null;
  category_id: string | null;
  confidence: string | number | null;
  review_status: string;
  spend_transaction_id: string | null;
};

export type CategoryRow = {
  id: string;
  parent_id: string | null;
  name: string;
};

export function isPremium(profile: ProfileRow | undefined): boolean {
  if (!profile) return false;
  if (profile.premium_status === "active" || profile.premium_status === "trialing") {
    return true;
  }
  if (!profile.premium_until) return false;
  const until = new Date(profile.premium_until);
  return Number.isFinite(until.getTime()) && until.getTime() > Date.now();
}

export async function ensureProfile(userId: string): Promise<ProfileRow> {
  const rows = await query<ProfileRow>(
    `INSERT INTO profiles (id)
     VALUES ($1)
     ON CONFLICT (id) DO UPDATE SET id = profiles.id
     RETURNING id, premium_status, stripe_customer_id, premium_until`,
    [userId],
  );
  return rows[0];
}

export async function getProfile(userId: string): Promise<ProfileRow | undefined> {
  const rows = await query<ProfileRow>(
    `SELECT id, premium_status, stripe_customer_id, premium_until
     FROM profiles
     WHERE id = $1`,
    [userId],
  );
  return rows[0];
}

export async function setStripeCustomer(userId: string, customerId: string): Promise<void> {
  await query(
    `UPDATE profiles
     SET stripe_customer_id = $2
     WHERE id = $1`,
    [userId, customerId],
  );
}

export async function updatePremiumByCustomer(input: {
  customerId: string;
  status: string;
  premiumUntil: Date | null;
  userId?: string | null;
}): Promise<void> {
  if (input.userId) {
    await query(
      `INSERT INTO profiles (id, premium_status, stripe_customer_id, premium_until)
       VALUES ($1, $2, $3, $4)
       ON CONFLICT (id) DO UPDATE SET
         premium_status = EXCLUDED.premium_status,
         stripe_customer_id = COALESCE(EXCLUDED.stripe_customer_id, profiles.stripe_customer_id),
         premium_until = EXCLUDED.premium_until`,
      [input.userId, input.status, input.customerId, input.premiumUntil],
    );
    return;
  }

  await query(
    `UPDATE profiles
     SET premium_status = $2,
         premium_until = $3
     WHERE stripe_customer_id = $1`,
    [input.customerId, input.status, input.premiumUntil],
  );
}

export async function listUserCategories(userId: string): Promise<CategoryRow[]> {
  return query<CategoryRow>(
    `SELECT id, parent_id, name
     FROM categories
     WHERE user_id = $1
     ORDER BY sort_order, name`,
    [userId],
  );
}

export async function userOwnsCategory(userId: string, categoryId: string): Promise<boolean> {
  const rows = await query<{ id: string }>(
    `SELECT id FROM categories WHERE id = $1 AND user_id = $2`,
    [categoryId, userId],
  );
  return rows.length > 0;
}
