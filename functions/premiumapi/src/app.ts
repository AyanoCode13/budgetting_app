import { Hono } from "hono";
import { verifyUserJwt } from "./auth.js";
import {
  applyStripeEvent,
  constructStripeEvent,
  createCheckoutSession,
  createPortalSession,
  stripeClient,
} from "./billing.js";
import {
  completeBankCallback,
  confirmBankTransaction,
  connectBank,
  ignoreBankTransaction,
  institutionsForUser,
  syncBanks,
  updateBankTransactionCategory,
} from "./banks.js";
import { loadEnv, missingRuntimeEnv } from "./env.js";
import { corsHeaders, HttpError, jsonError, readJson, withCors } from "./http.js";

const app = new Hono();

app.options("*", (c) => new Response(null, { status: 204, headers: corsHeaders(c.req.raw) }));

app.get("/", (c) =>
  c.json({
    ok: true,
    service: "premiumapi",
    routes: [
      "POST /billing/checkout",
      "POST /billing/portal",
      "POST /billing/webhook",
      "GET /banks/institutions",
      "POST /banks/connect",
      "POST /banks/callback",
      "POST /banks/sync",
      "POST /banks/transactions/:id/confirm",
      "POST /banks/transactions/:id/ignore",
      "POST /banks/transactions/:id/category",
    ],
  }),
);

app.post("/billing/webhook", async (c) => {
  const env = loadEnv();
  const stripe = stripeClient(env.stripeSecretKey);
  const rawBody = await c.req.text();
  const event = constructStripeEvent(
    stripe,
    rawBody,
    c.req.header("stripe-signature") ?? null,
    env.stripeWebhookSecret,
  );
  await applyStripeEvent(stripe, event);
  return c.json({ received: true });
});

async function requireUser(request: Request): Promise<string> {
  const env = loadEnv();
  return verifyUserJwt(request, {
    jwksUrl: env.authJwksUrl,
    authBaseUrl: env.authBaseUrl,
  });
}

app.post("/billing/checkout", async (c) => {
  const env = loadEnv();
  const userId = await requireUser(c.req.raw);
  const stripe = stripeClient(env.stripeSecretKey);
  return c.json(await createCheckoutSession(stripe, env, userId));
});

app.post("/billing/portal", async (c) => {
  const env = loadEnv();
  const userId = await requireUser(c.req.raw);
  const stripe = stripeClient(env.stripeSecretKey);
  return c.json(await createPortalSession(stripe, env, userId));
});

app.get("/banks/institutions", async (c) => {
  const env = loadEnv();
  const userId = await requireUser(c.req.raw);
  const country = c.req.query("country") ?? "RO";
  return c.json(await institutionsForUser(userId, env, country));
});

app.post("/banks/connect", async (c) => {
  const env = loadEnv();
  const userId = await requireUser(c.req.raw);
  const body = await readJson<{
    institution_id?: unknown;
    redirect_url?: unknown;
    language?: unknown;
    country?: unknown;
  }>(c.req.raw);
  return c.json(await connectBank(userId, env, body));
});

app.post("/banks/callback", async (c) => {
  const env = loadEnv();
  const userId = await requireUser(c.req.raw);
  const body = await readJson<{
    connection_id?: unknown;
    requisition_id?: unknown;
    ref?: unknown;
  }>(c.req.raw);
  return c.json(await completeBankCallback(userId, env, body));
});

app.post("/banks/sync", async (c) => {
  const env = loadEnv();
  const userId = await requireUser(c.req.raw);
  return c.json(await syncBanks(userId, env));
});

app.post("/banks/transactions/:id/confirm", async (c) => {
  const env = loadEnv();
  const userId = await requireUser(c.req.raw);
  const body = await readJson<{ category_id?: unknown }>(c.req.raw);
  return c.json(await confirmBankTransaction(userId, env, c.req.param("id"), body));
});

app.post("/banks/transactions/:id/ignore", async (c) => {
  const env = loadEnv();
  const userId = await requireUser(c.req.raw);
  return c.json(await ignoreBankTransaction(userId, env, c.req.param("id")));
});

app.post("/banks/transactions/:id/category", async (c) => {
  const env = loadEnv();
  const userId = await requireUser(c.req.raw);
  const body = await readJson<{ category_id?: unknown }>(c.req.raw);
  return c.json(await updateBankTransactionCategory(userId, env, c.req.param("id"), body));
});

app.onError((error, c) => {
  if (error instanceof HttpError) {
    return jsonError(error.status, error.message, error.code);
  }
  const missing = missingRuntimeEnv();
  if (missing.length && error instanceof Error && error.message.endsWith(" is required")) {
    return jsonError(500, "Function is missing required secrets", "misconfigured");
  }
  console.error(error);
  return jsonError(500, "Internal server error", "internal_error");
});

const handler = {
  async fetch(request: Request) {
    const response = await app.fetch(request);
    return withCors(request, response);
  },
};

export default handler;
export { app };
