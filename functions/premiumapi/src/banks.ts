import type { PoolClient } from "pg";
import type { FunctionEnv } from "./env.js";
import {
  type BankAccountRow,
  type BankConnectionRow,
  type BankTransactionRow,
  ensureProfile,
  isPremium,
  listUserCategories,
  query,
  userOwnsCategory,
  withTransaction,
} from "./db.js";
import { decryptSecret, encryptSecret, parseEncryptionKey } from "./crypto.js";
import {
  createAgreement,
  createRequisition,
  descriptionOf,
  getAccessToken,
  getAccountDetails,
  getRequisition,
  listBookedTransactions,
  listInstitutions,
  merchantOf,
  providerTransactionId,
} from "./gocardless.js";
import { HttpError, isUuid } from "./http.js";
import { isCredit, isDebit, spendAmount, toDateOnly } from "./money.js";
import { suggestCategory } from "./categorizer.js";

async function requirePremium(userId: string) {
  const profile = await ensureProfile(userId);
  if (!isPremium(profile)) {
    throw new HttpError(402, "Premium is required", "premium_required");
  }
  return profile;
}

async function storedRefresh(userId: string, key: Buffer): Promise<string | null> {
  const rows = await query<{ refresh_token_encrypted: string | null }>(
    `SELECT refresh_token_encrypted
     FROM bank_connections
     WHERE user_id = $1 AND refresh_token_encrypted IS NOT NULL
     ORDER BY created_at DESC
     LIMIT 1`,
    [userId],
  );
  const encrypted = rows[0]?.refresh_token_encrypted;
  if (!encrypted) return null;
  try {
    return decryptSecret(encrypted, key);
  } catch {
    return null;
  }
}

function ibanLast4(iban: string | undefined): string | null {
  if (!iban) return null;
  const last4 = iban.replace(/\s+/g, "").slice(-4);
  return /^[0-9]{4}$/.test(last4) ? last4 : null;
}

async function persistTokens(
  connectionId: string,
  userId: string,
  access: string,
  refresh: string,
  key: Buffer,
  accessExpiresAt: number,
) {
  await query(
    `UPDATE bank_connections
     SET access_token_encrypted = $3,
         refresh_token_encrypted = $4,
         token_expires_at = $5,
         updated_at = now()
     WHERE id = $1 AND user_id = $2`,
    [
      connectionId,
      userId,
      encryptSecret(access, key),
      encryptSecret(refresh, key),
      new Date(accessExpiresAt).toISOString(),
    ],
  );
}

async function tokensFor(userId: string, env: FunctionEnv) {
  const key = parseEncryptionKey(env.tokenEncryptionKey);
  const refresh = await storedRefresh(userId, key);
  const pair = await getAccessToken({
    secretId: env.gocardlessSecretId,
    secretKey: env.gocardlessSecretKey,
    storedRefresh: refresh,
  });
  return { pair, key };
}

export async function institutionsForUser(
  userId: string,
  env: FunctionEnv,
  country: string,
) {
  await requirePremium(userId);
  const normalized = country.trim().toUpperCase();
  if (!/^[A-Z]{2}$/.test(normalized)) {
    throw new HttpError(400, "country must be a two-letter code", "invalid_request");
  }
  const { pair } = await tokensFor(userId, env);
  const institutions = await listInstitutions(pair.access, normalized);
  return {
    institutions: institutions.map((institution) => ({
      id: institution.id,
      name: institution.name,
      bic: institution.bic ?? null,
      logo: institution.logo ?? null,
      countries: institution.countries ?? [],
    })),
  };
}

export async function connectBank(
  userId: string,
  env: FunctionEnv,
  body: {
    institution_id?: unknown;
    redirect_url?: unknown;
    language?: unknown;
    country?: unknown;
  },
) {
  await requirePremium(userId);
  const institutionId =
    typeof body.institution_id === "string" ? body.institution_id.trim() : "";
  if (!institutionId) {
    throw new HttpError(400, "institution_id is required", "invalid_request");
  }
  const country =
    typeof body.country === "string" && /^[A-Za-z]{2}$/.test(body.country.trim())
      ? body.country.trim().toUpperCase()
      : "RO";
  const redirect =
    typeof body.redirect_url === "string" && body.redirect_url.trim()
      ? body.redirect_url.trim()
      : env.gocardlessRedirectUrl;
  const language = typeof body.language === "string" ? body.language : "EN";

  const { pair, key } = await tokensFor(userId, env);
  const institutions = await listInstitutions(pair.access, country);
  const institution = institutions.find((item) => item.id === institutionId);
  const agreement = await createAgreement(pair.access, institutionId);
  const connectionId = crypto.randomUUID();
  const requisition = await createRequisition({
    accessToken: pair.access,
    institutionId,
    redirect,
    reference: connectionId,
    agreementId: agreement.id,
    language,
  });

  const consentExpires = new Date();
  consentExpires.setUTCDate(
    consentExpires.getUTCDate() + (agreement.access_valid_for_days || 90),
  );

  await query(
    `INSERT INTO bank_connections (
       id, user_id, provider, provider_requisition_id, institution_id, institution_name,
       country, status, consent_expires_at, access_token_encrypted, refresh_token_encrypted,
       token_expires_at
     ) VALUES ($1,$2,'gocardless',$3,$4,$5,$6,'created',$7,$8,$9,$10)`,
    [
      connectionId,
      userId,
      requisition.id,
      institutionId,
      institution?.name ?? institutionId,
      country,
      consentExpires.toISOString(),
      encryptSecret(pair.access, key),
      encryptSecret(pair.refresh, key),
      new Date(pair.accessExpiresAt).toISOString(),
    ],
  );

  return {
    connection_id: connectionId,
    requisition_id: requisition.id,
    redirect_url: requisition.link,
  };
}

async function loadConnection(
  userId: string,
  connectionId?: string,
  requisitionId?: string,
): Promise<BankConnectionRow> {
  const rows = await query<BankConnectionRow>(
    `SELECT id, user_id, institution_id, institution_name, provider_requisition_id, country,
            status, consent_expires_at, access_token_encrypted, refresh_token_encrypted
     FROM bank_connections
     WHERE user_id = $1
       AND ($2::uuid IS NULL OR id = $2)
       AND ($3::text IS NULL OR provider_requisition_id = $3)
     ORDER BY created_at DESC
     LIMIT 1`,
    [userId, connectionId ?? null, requisitionId ?? null],
  );
  if (!rows[0]) {
    throw new HttpError(404, "Bank connection not found", "not_found");
  }
  return rows[0];
}

export async function completeBankCallback(
  userId: string,
  env: FunctionEnv,
  body: { connection_id?: unknown; requisition_id?: unknown; ref?: unknown },
) {
  await requirePremium(userId);
  const rawConnection =
    (typeof body.connection_id === "string" && body.connection_id) ||
    (typeof (body as { ref?: unknown }).ref === "string"
      ? ((body as { ref?: string }).ref ?? "")
      : "");
  const connectionId = isUuid(rawConnection) ? rawConnection : undefined;
  const requisitionId =
    typeof body.requisition_id === "string" ? body.requisition_id.trim() : undefined;
  if (!connectionId && !requisitionId) {
    throw new HttpError(400, "connection_id or requisition_id is required", "invalid_request");
  }

  const connection = await loadConnection(userId, connectionId, requisitionId);
  const { pair, key } = await tokensFor(userId, env);
  await persistTokens(
    connection.id,
    userId,
    pair.access,
    pair.refresh,
    key,
    pair.accessExpiresAt,
  );

  if (!connection.provider_requisition_id) {
    throw new HttpError(409, "Bank connection is missing a requisition", "consent_incomplete");
  }
  const requisition = await getRequisition(pair.access, connection.provider_requisition_id);
  if (requisition.status !== "LN" && requisition.accounts.length === 0) {
    throw new HttpError(409, "Bank consent is not complete", "consent_incomplete");
  }

  const accounts: BankAccountRow[] = [];
  for (const providerAccountId of requisition.accounts) {
    let details: Awaited<ReturnType<typeof getAccountDetails>> = {};
    try {
      details = await getAccountDetails(pair.access, providerAccountId);
    } catch {
      details = {};
    }
    const existing = await query<BankAccountRow>(
      `SELECT id, user_id, connection_id, provider_account_id, iban_last4, name, currency, status
       FROM bank_accounts
       WHERE user_id = $1 AND provider_account_id = $2`,
      [userId, providerAccountId],
    );
    const name = details.displayName ?? details.name ?? details.ownerName ?? null;
    const rows = existing[0]
      ? await query<BankAccountRow>(
          `UPDATE bank_accounts
           SET iban_last4 = COALESCE($3, iban_last4),
               name = COALESCE($4, name),
               currency = COALESCE($5, currency),
               status = 'active',
               connection_id = $6,
               updated_at = now()
           WHERE id = $1 AND user_id = $2
           RETURNING id, user_id, connection_id, provider_account_id, iban_last4, name, currency, status`,
          [
            existing[0].id,
            userId,
            ibanLast4(details.iban),
            name,
            details.currency ?? null,
            connection.id,
          ],
        )
      : await query<BankAccountRow>(
          `INSERT INTO bank_accounts (
             user_id, connection_id, provider_account_id, iban_last4, name, currency, status
           ) VALUES ($1,$2,$3,$4,$5,$6,'active')
           RETURNING id, user_id, connection_id, provider_account_id, iban_last4, name, currency, status`,
          [
            userId,
            connection.id,
            providerAccountId,
            ibanLast4(details.iban),
            name,
            details.currency ?? null,
          ],
        );
    if (rows[0]) accounts.push(rows[0]);
  }

  await query(
    `UPDATE bank_connections
     SET status = 'linked', updated_at = now()
     WHERE id = $1 AND user_id = $2`,
    [connection.id, userId],
  );

  return {
    connection_id: connection.id,
    accounts: accounts.map((account) => ({
      id: account.id,
      provider_account_id: account.provider_account_id,
      iban_last4: account.iban_last4,
      name: account.name,
      currency: account.currency,
      status: account.status,
    })),
  };
}

async function lastBookedDate(accountId: string): Promise<string | undefined> {
  const rows = await query<{ booked_on: string }>(
    `SELECT booked_on::text AS booked_on
     FROM bank_transactions
     WHERE account_id = $1
     ORDER BY booked_on DESC
     LIMIT 1`,
    [accountId],
  );
  if (!rows[0]) return undefined;
  const date = new Date(`${rows[0].booked_on}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() - 2);
  return date.toISOString().slice(0, 10);
}

export async function syncBanks(userId: string, env: FunctionEnv) {
  await requirePremium(userId);
  const { pair, key } = await tokensFor(userId, env);
  const connections = await query<BankConnectionRow>(
    `SELECT id, user_id, institution_id, institution_name, provider_requisition_id, country,
            status, consent_expires_at, access_token_encrypted, refresh_token_encrypted
     FROM bank_connections
     WHERE user_id = $1 AND status = 'linked'`,
    [userId],
  );
  if (connections[0]) {
    await persistTokens(
      connections[0].id,
      userId,
      pair.access,
      pair.refresh,
      key,
      pair.accessExpiresAt,
    );
  }

  const accounts = await query<BankAccountRow>(
    `SELECT id, user_id, connection_id, provider_account_id, iban_last4, name, currency, status
     FROM bank_accounts
     WHERE user_id = $1 AND status = 'active'`,
    [userId],
  );
  const categories = await listUserCategories(userId);

  let imported = 0;
  let categorized = 0;
  for (const account of accounts) {
    const dateFrom = await lastBookedDate(account.id);
    const booked = await listBookedTransactions(
      pair.access,
      account.provider_account_id,
      dateFrom,
    );
    for (const tx of booked) {
      const amountRaw = tx.transactionAmount?.amount;
      const currency = tx.transactionAmount?.currency ?? account.currency ?? "RON";
      const bookedOn = tx.bookingDate ?? tx.valueDate;
      if (!amountRaw || !bookedOn) continue;
      const amount = Number(amountRaw);
      if (!Number.isFinite(amount) || amount === 0) continue;

      const providerId = providerTransactionId(account.provider_account_id, tx);
      const inserted = await query<BankTransactionRow>(
        `INSERT INTO bank_transactions (
           user_id, account_id, provider_transaction_id, amount, currency, booked_on,
           merchant, description, review_status
         ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,'pending')
         ON CONFLICT (provider_transaction_id) DO NOTHING
         RETURNING id, user_id, account_id, provider_transaction_id, amount, currency,
                   booked_on::text AS booked_on, merchant, description,
                   category_id, confidence, review_status, spend_transaction_id`,
        [
          userId,
          account.id,
          providerId,
          amount,
          currency,
          toDateOnly(bookedOn),
          merchantOf(tx),
          descriptionOf(tx),
        ],
      );
      const row = inserted[0];
      if (!row) continue;
      imported += 1;

      if (!isDebit(row.amount)) {
        continue;
      }

      const suggestion = await suggestCategory(
        {
          merchant: row.merchant,
          description: row.description,
          amount: Number(row.amount),
          currency: row.currency,
          bookedOn: row.booked_on,
          categories,
        },
        {
          baseUrl: env.aiGatewayBaseUrl,
          token: env.aiGatewayToken,
          model: env.categorizerModel,
        },
      );

      await query(
        `UPDATE bank_transactions
         SET category_id = $3,
             confidence = $4,
             updated_at = now()
         WHERE id = $1 AND user_id = $2 AND review_status = 'pending'`,
        [row.id, userId, suggestion.categoryId, suggestion.confidence],
      );
      if (suggestion.categoryId) categorized += 1;
    }
  }

  return { imported, categorized };
}

export async function confirmBankTransaction(
  userId: string,
  env: FunctionEnv,
  transactionId: string,
  body: { category_id?: unknown },
) {
  await requirePremium(userId);
  if (!isUuid(transactionId)) {
    throw new HttpError(400, "Invalid transaction id", "invalid_request");
  }

  return withTransaction(async (client) => {
    const existing = await client.query<BankTransactionRow>(
      `SELECT id, user_id, account_id, provider_transaction_id, amount, currency,
              booked_on::text AS booked_on, merchant, description,
              category_id, confidence, review_status, spend_transaction_id
       FROM bank_transactions
       WHERE id = $1 AND user_id = $2
       FOR UPDATE`,
      [transactionId, userId],
    );
    const row = existing.rows[0];
    if (!row) {
      throw new HttpError(404, "Transaction not found", "not_found");
    }
    if (row.review_status === "confirmed") {
      return {
        bank_transaction_id: row.id,
        review_status: row.review_status,
        spend_transaction_id: row.spend_transaction_id,
      };
    }
    if (row.review_status !== "pending") {
      throw new HttpError(409, "Transaction is not pending", "not_pending");
    }
    if (isCredit(row.amount) || !isDebit(row.amount)) {
      throw new HttpError(400, "Credits stay in the inbox", "credit_not_spend");
    }

    const requested =
      typeof body.category_id === "string" && body.category_id.trim()
        ? body.category_id.trim()
        : row.category_id;
    if (!requested || !isUuid(requested)) {
      throw new HttpError(400, "category_id is required", "category_required");
    }
    if (!(await userOwnsCategory(userId, requested))) {
      throw new HttpError(400, "category_id must be an existing user category", "invalid_category");
    }

    const notes = [row.merchant, row.description].filter(Boolean).join(" — ") || null;
    const spend = await client.query<{ id: string }>(
      `INSERT INTO spend_transactions (user_id, category_id, amount, spent_on, notes)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING id`,
      [userId, requested, spendAmount(row.amount), row.booked_on, notes],
    );

    await client.query(
      `UPDATE bank_transactions
       SET review_status = 'confirmed',
           category_id = $3,
           spend_transaction_id = $4,
           updated_at = now()
       WHERE id = $1 AND user_id = $2`,
      [row.id, userId, requested, spend.rows[0].id],
    );

    return {
      bank_transaction_id: row.id,
      review_status: "confirmed",
      spend_transaction_id: spend.rows[0].id,
      category_id: requested,
      amount: spendAmount(row.amount),
      spent_on: row.booked_on,
    };
  });
}

async function loadOwnedTransaction(
  client: PoolClient,
  userId: string,
  transactionId: string,
): Promise<BankTransactionRow> {
  const existing = await client.query<BankTransactionRow>(
    `SELECT id, user_id, account_id, provider_transaction_id, amount, currency,
            booked_on::text AS booked_on, merchant, description,
            category_id, confidence, review_status, spend_transaction_id
     FROM bank_transactions
     WHERE id = $1 AND user_id = $2
     FOR UPDATE`,
    [transactionId, userId],
  );
  const row = existing.rows[0];
  if (!row) {
    throw new HttpError(404, "Transaction not found", "not_found");
  }
  return row;
}

export async function ignoreBankTransaction(
  userId: string,
  _env: FunctionEnv,
  transactionId: string,
) {
  await requirePremium(userId);
  if (!isUuid(transactionId)) {
    throw new HttpError(400, "Invalid transaction id", "invalid_request");
  }

  return withTransaction(async (client) => {
    const row = await loadOwnedTransaction(client, userId, transactionId);
    if (row.review_status === "ignored") {
      return {
        bank_transaction_id: row.id,
        review_status: row.review_status,
        spend_transaction_id: row.spend_transaction_id,
      };
    }
    if (row.review_status !== "pending") {
      throw new HttpError(409, "Transaction is not pending", "not_pending");
    }

    await client.query(
      `UPDATE bank_transactions
       SET review_status = 'ignored',
           updated_at = now()
       WHERE id = $1 AND user_id = $2 AND review_status = 'pending'`,
      [row.id, userId],
    );

    return {
      bank_transaction_id: row.id,
      review_status: "ignored",
      spend_transaction_id: null,
      category_id: row.category_id,
    };
  });
}

export async function updateBankTransactionCategory(
  userId: string,
  _env: FunctionEnv,
  transactionId: string,
  body: { category_id?: unknown },
) {
  await requirePremium(userId);
  if (!isUuid(transactionId)) {
    throw new HttpError(400, "Invalid transaction id", "invalid_request");
  }

  const categoryId =
    typeof body.category_id === "string" ? body.category_id.trim() : "";
  if (!categoryId || !isUuid(categoryId)) {
    throw new HttpError(400, "category_id is required", "category_required");
  }
  if (!(await userOwnsCategory(userId, categoryId))) {
    throw new HttpError(400, "category_id must be an existing user category", "invalid_category");
  }

  return withTransaction(async (client) => {
    const row = await loadOwnedTransaction(client, userId, transactionId);
    if (row.review_status !== "pending") {
      throw new HttpError(409, "Transaction is not pending", "not_pending");
    }

    await client.query(
      `UPDATE bank_transactions
       SET category_id = $3,
           updated_at = now()
       WHERE id = $1 AND user_id = $2 AND review_status = 'pending'`,
      [row.id, userId, categoryId],
    );

    return {
      bank_transaction_id: row.id,
      review_status: "pending",
      category_id: categoryId,
    };
  });
}
