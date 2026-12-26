import { Hono } from "hono";
import Stripe from "stripe";

import { AuthError, requireUserId } from "./auth";
import { suggestCategory, type CategoryRow } from "./categorize";
import { query } from "./db";
import {
  ConfigError,
  createRequisition,
  getAccountDetails,
  getRequisition,
  listAccountTransactions,
  listInstitutions,
} from "./gocardless";
import {
  loadPremium,
  PremiumError,
  requirePremium,
  setPremium,
} from "./premium";

const app = new Hono();

function corsHeaders(request: Request): HeadersInit {
  const origin = request.headers.get("origin") ?? "*";
  return {
    "Access-Control-Allow-Origin": origin,
    "Access-Control-Allow-Headers": "Authorization, Content-Type",
    "Access-Control-Allow-Methods": "GET,POST,OPTIONS",
    Vary: "Origin",
  };
}

app.use("*", async (c, next) => {
  if (c.req.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: corsHeaders(c.req.raw) });
  }
  await next();
  const headers = corsHeaders(c.req.raw);
  for (const [key, value] of Object.entries(headers)) {
    c.header(key, value);
  }
});

app.onError((err, c) => {
  if (err instanceof AuthError) {
    return c.json({ error: "Unauthorized" }, 401);
  }
  if (err instanceof PremiumError) {
    return c.json({ error: "Premium required" }, 402);
  }
  if (err instanceof ConfigError) {
    return c.json({ error: err.message }, 503);
  }
  console.error(err);
  return c.json({ error: "Server error" }, 500);
});

function publicBase(request: Request): string {
  return (
    process.env.PUBLIC_BASE_URL?.replace(/\/$/, "") ||
    new URL(request.url).origin
  );
}

function stripeClient(): Stripe {
  const key = process.env.STRIPE_SECRET_KEY;
  if (!key) throw new ConfigError("Billing is not configured");
  return new Stripe(key);
}

function htmlPage(title: string, body: string): Response {
  return new Response(
    `<!doctype html><html><head><meta charset="utf-8"><title>${title}</title></head><body><h1>${title}</h1><p>${body}</p></body></html>`,
    { headers: { "Content-Type": "text/html; charset=utf-8" } },
  );
}

app.get("/health", (c) => c.json({ ok: true }));

app.get("/billing/success", () =>
  htmlPage("Premium active", "You can return to the Budget app."),
);
app.get("/billing/cancel", () =>
  htmlPage("Checkout canceled", "You can return to the Budget app."),
);
app.get("/banks/return", () =>
  htmlPage("Bank connected", "Return to the Budget app and tap Finish linking."),
);

app.get("/billing/status", async (c) => {
  const userId = await requireUserId(c.req.raw);
  const profile = await loadPremium(userId);
  return c.json({
    premiumStatus: profile.premium_status,
    premiumUntil: profile.premium_until,
    active:
      profile.premium_status === "active" &&
      (!profile.premium_until ||
        new Date(profile.premium_until).getTime() > Date.now()),
  });
});

app.post("/billing/checkout", async (c) => {
  const userId = await requireUserId(c.req.raw);
  const priceId = process.env.STRIPE_PRICE_ID;
  if (!priceId) throw new ConfigError("Billing is not configured");
  const stripe = stripeClient();
  const profile = await loadPremium(userId);
  const base = publicBase(c.req.raw);
  const session = await stripe.checkout.sessions.create({
    mode: "subscription",
    line_items: [{ price: priceId, quantity: 1 }],
    success_url: `${base}/billing/success`,
    cancel_url: `${base}/billing/cancel`,
    client_reference_id: userId,
    metadata: { userId },
    customer: profile.stripe_customer_id ?? undefined,
  });
  return c.json({ url: session.url });
});

app.post("/billing/portal", async (c) => {
  const userId = await requireUserId(c.req.raw);
  const stripe = stripeClient();
  const profile = await loadPremium(userId);
  if (!profile.stripe_customer_id) {
    return c.json({ error: "No billing customer" }, 400);
  }
  const portal = await stripe.billingPortal.sessions.create({
    customer: profile.stripe_customer_id,
    return_url: `${publicBase(c.req.raw)}/billing/success`,
  });
  return c.json({ url: portal.url });
});

app.post("/billing/webhook", async (c) => {
  const secret = process.env.STRIPE_WEBHOOK_SECRET;
  if (!secret) throw new ConfigError("Billing is not configured");
  const stripe = stripeClient();
  const signature = c.req.header("stripe-signature");
  if (!signature) return c.json({ error: "Missing signature" }, 400);
  const payload = await c.req.text();
  let event: Stripe.Event;
  try {
    event = stripe.webhooks.constructEvent(payload, signature, secret);
  } catch {
    return c.json({ error: "Invalid signature" }, 400);
  }

  if (event.type === "checkout.session.completed") {
    const session = event.data.object as Stripe.Checkout.Session;
    const userId =
      session.client_reference_id ?? session.metadata?.userId ?? null;
    const customerId =
      typeof session.customer === "string" ? session.customer : null;
    if (userId) {
      await setPremium({
        userId,
        status: "active",
        customerId,
        until: null,
      });
    }
  }

  if (
    event.type === "customer.subscription.updated" ||
    event.type === "customer.subscription.deleted"
  ) {
    const subscription = event.data.object as Stripe.Subscription;
    const customerId =
      typeof subscription.customer === "string"
        ? subscription.customer
        : subscription.customer.id;
    const rows = await query<{ id: string }>(
      "SELECT id FROM profiles WHERE stripe_customer_id = $1",
      [customerId],
    );
    const userId = rows[0]?.id;
    if (userId) {
      const status =
        subscription.status === "active" || subscription.status === "trialing"
          ? "active"
          : subscription.status === "past_due"
            ? "past_due"
            : "canceled";
      const periodEnd =
        "current_period_end" in subscription
          ? Number(
              (subscription as Stripe.Subscription & {
                current_period_end?: number;
              }).current_period_end,
            )
          : subscription.items.data[0]?.current_period_end;
      const until = periodEnd ? new Date(periodEnd * 1000) : null;
      await setPremium({ userId, status, customerId, until });
    }
  }

  return c.json({ received: true });
});

app.get("/banks/institutions", async (c) => {
  const userId = await requireUserId(c.req.raw);
  await requirePremium(userId);
  const country = (c.req.query("country") ?? "RO").toUpperCase();
  const institutions = await listInstitutions(country);
  return c.json(
    institutions.map((item) => ({
      id: item.id,
      name: item.name,
      logo: item.logo ?? null,
    })),
  );
});

app.post("/banks/connect", async (c) => {
  const userId = await requireUserId(c.req.raw);
  await requirePremium(userId);
  const body = await c.req.json<{
    institutionId?: string;
    institutionName?: string;
    language?: string;
  }>();
  if (!body.institutionId) {
    return c.json({ error: "institutionId required" }, 400);
  }
  const connection = await query<{ id: string }>(
    `INSERT INTO bank_connections (user_id, institution_id, institution_name, status)
     VALUES ($1, $2, $3, 'pending')
     RETURNING id`,
    [userId, body.institutionId, body.institutionName ?? null],
  );
  const connectionId = connection[0].id;
  const requisition = await createRequisition({
    institutionId: body.institutionId,
    redirect: `${publicBase(c.req.raw)}/banks/return`,
    reference: connectionId,
    language: body.language,
  });
  await query(
    `INSERT INTO bank_connection_secrets (connection_id, user_id, requisition_id)
     VALUES ($1, $2, $3)`,
    [connectionId, userId, requisition.id],
  );
  return c.json({ connectionId, url: requisition.link });
});

app.post("/banks/callback", async (c) => {
  const userId = await requireUserId(c.req.raw);
  await requirePremium(userId);
  const body = await c.req.json<{ connectionId?: string }>();
  if (!body.connectionId) {
    return c.json({ error: "connectionId required" }, 400);
  }
  const secrets = await query<{ requisition_id: string }>(
    `SELECT requisition_id FROM bank_connection_secrets
     WHERE connection_id = $1 AND user_id = $2`,
    [body.connectionId, userId],
  );
  if (!secrets[0]) return c.json({ error: "Connection not found" }, 404);
  const requisition = await getRequisition(secrets[0].requisition_id);
  if (requisition.status !== "LN" || requisition.accounts.length === 0) {
    return c.json({ error: "Bank consent is not complete", status: requisition.status }, 409);
  }

  for (const providerAccountId of requisition.accounts) {
    let name: string | null = null;
    let ibanLast4: string | null = null;
    let currency: string | null = null;
    try {
      const details = await getAccountDetails(providerAccountId);
      name = details.account?.name ?? null;
      currency = details.account?.currency ?? null;
      const iban = details.account?.iban ?? "";
      ibanLast4 = iban.length >= 4 ? iban.slice(-4) : null;
    } catch {
      // Details can lag behind consent; still store the account id.
    }
    await query(
      `INSERT INTO bank_accounts
         (user_id, connection_id, provider_account_id, name, iban_last4, currency)
       VALUES ($1, $2, $3, $4, $5, $6)
       ON CONFLICT (user_id, provider_account_id) DO UPDATE SET
         connection_id = EXCLUDED.connection_id,
         name = COALESCE(EXCLUDED.name, bank_accounts.name),
         iban_last4 = COALESCE(EXCLUDED.iban_last4, bank_accounts.iban_last4),
         currency = COALESCE(EXCLUDED.currency, bank_accounts.currency)`,
      [userId, body.connectionId, providerAccountId, name, ibanLast4, currency],
    );
  }

  await query(
    `UPDATE bank_connections
     SET status = 'linked', updated_at = now(),
         consent_expires_at = now() + interval '90 days'
     WHERE id = $1 AND user_id = $2`,
    [body.connectionId, userId],
  );
  return c.json({ ok: true, accounts: requisition.accounts.length });
});

app.post("/banks/sync", async (c) => {
  const userId = await requireUserId(c.req.raw);
  await requirePremium(userId);
  const accounts = await query<{
    id: string;
    provider_account_id: string;
  }>(
    `SELECT a.id, a.provider_account_id
     FROM bank_accounts a
     JOIN bank_connections c ON c.id = a.connection_id
     WHERE a.user_id = $1 AND c.status = 'linked'`,
    [userId],
  );
  const categories = await query<CategoryRow>(
    "SELECT id, name, parent_id FROM categories WHERE user_id = $1",
    [userId],
  );

  let imported = 0;
  for (const account of accounts) {
    const txs = await listAccountTransactions(account.provider_account_id);
    for (const tx of txs.booked) {
      const providerId =
        tx.internalTransactionId ?? tx.transactionId ?? null;
      const amountRaw = Number(tx.transactionAmount?.amount ?? "0");
      if (!providerId || !Number.isFinite(amountRaw) || amountRaw === 0) {
        continue;
      }
      const bookedOn = tx.bookingDate ?? tx.valueDate;
      if (!bookedOn) continue;
      const direction = amountRaw < 0 ? "debit" : "credit";
      const amount = Math.abs(amountRaw);
      const merchant = tx.creditorName ?? tx.debtorName ?? null;
      const description = tx.remittanceInformationUnstructured ?? null;
      const suggestion =
        direction === "debit"
          ? await suggestCategory({
              merchant,
              description,
              amount,
              currency: tx.transactionAmount?.currency ?? null,
              bookedOn,
              categories,
            })
          : { categoryId: null, confidence: 0 };

      const inserted = await query<{ id: string }>(
        `INSERT INTO bank_transactions (
           user_id, account_id, provider_transaction_id, amount, currency,
           booked_on, merchant, description, direction,
           suggested_category_id, confidence, review_status
         ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,'pending')
         ON CONFLICT (user_id, provider_transaction_id) DO NOTHING
         RETURNING id`,
        [
          userId,
          account.id,
          providerId,
          amount,
          tx.transactionAmount?.currency ?? null,
          bookedOn,
          merchant,
          description,
          direction,
          suggestion.categoryId,
          suggestion.confidence,
        ],
      );
      if (inserted[0]) imported += 1;
    }
  }
  return c.json({ imported });
});

app.post("/banks/transactions/:id/confirm", async (c) => {
  const userId = await requireUserId(c.req.raw);
  await requirePremium(userId);
  const id = c.req.param("id");
  const body = await c.req.json<{ categoryId?: string }>().catch(() => ({}));
  const rows = await query<{
    id: string;
    amount: string;
    booked_on: string;
    merchant: string | null;
    description: string | null;
    direction: string;
    suggested_category_id: string | null;
    review_status: string;
  }>(
    `SELECT id, amount, booked_on, merchant, description, direction,
            suggested_category_id, review_status
     FROM bank_transactions
     WHERE id = $1 AND user_id = $2`,
    [id, userId],
  );
  const tx = rows[0];
  if (!tx) return c.json({ error: "Not found" }, 404);
  if (tx.review_status !== "pending") {
    return c.json({ error: "Already reviewed" }, 409);
  }
  if (tx.direction !== "debit") {
    return c.json({ error: "Only debit transactions can be logged as spend" }, 400);
  }
  const categoryId = body.categoryId ?? tx.suggested_category_id;
  if (!categoryId) {
    return c.json({ error: "categoryId required" }, 400);
  }
  const owned = await query<{ id: string }>(
    "SELECT id FROM categories WHERE id = $1 AND user_id = $2",
    [categoryId, userId],
  );
  if (!owned[0]) return c.json({ error: "Unknown category" }, 400);

  const notes = [tx.merchant, tx.description].filter(Boolean).join(" — ");
  const spend = await query<{ id: string }>(
    `INSERT INTO spend_transactions (user_id, category_id, amount, spent_on, notes)
     VALUES ($1, $2, $3, $4, $5)
     RETURNING id`,
    [userId, categoryId, tx.amount, tx.booked_on, notes || null],
  );
  await query(
    `UPDATE bank_transactions
     SET review_status = 'confirmed',
         suggested_category_id = $3,
         spend_transaction_id = $4,
         updated_at = now()
     WHERE id = $1 AND user_id = $2`,
    [id, userId, categoryId, spend[0].id],
  );
  return c.json({ spendTransactionId: spend[0].id });
});

app.post("/banks/transactions/:id/ignore", async (c) => {
  const userId = await requireUserId(c.req.raw);
  await requirePremium(userId);
  const id = c.req.param("id");
  const updated = await query<{ id: string }>(
    `UPDATE bank_transactions
     SET review_status = 'ignored', updated_at = now()
     WHERE id = $1 AND user_id = $2 AND review_status = 'pending'
     RETURNING id`,
    [id, userId],
  );
  if (!updated[0]) return c.json({ error: "Not found" }, 404);
  return c.json({ ok: true });
});

export default app;
