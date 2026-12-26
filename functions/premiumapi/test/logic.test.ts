import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { acceptSuggestion } from "../src/categorizer.js";
import { decryptSecret, encryptSecret, parseEncryptionKey } from "../src/crypto.js";
import { isCredit, isDebit, spendAmount } from "../src/money.js";
import { merchantOf, providerTransactionId } from "../src/gocardless.js";
import { constructStripeEvent, stripeClient } from "../src/billing.js";
import { HttpError } from "../src/http.js";
import handler from "../src/app.js";

const categories = [
  { id: "11111111-1111-4111-8111-111111111111", parent_id: null, name: "Groceries" },
  { id: "22222222-2222-4222-8222-222222222222", parent_id: null, name: "Transport" },
];

describe("token encryption", () => {
  it("round-trips a GoCardless token", () => {
    const key = parseEncryptionKey("a".repeat(64));
    const encrypted = encryptSecret("refresh-token", key);
    assert.equal(decryptSecret(encrypted, key), "refresh-token");
    assert.notEqual(encrypted, "refresh-token");
  });
});

describe("categorizer", () => {
  it("keeps a high-confidence existing category", () => {
    const result = acceptSuggestion(
      { category_id: categories[0].id, confidence: 0.91 },
      categories,
    );
    assert.equal(result.categoryId, categories[0].id);
  });

  it("drops invented categories and low confidence", () => {
    assert.equal(
      acceptSuggestion({ category_id: "invented", confidence: 0.99 }, categories).categoryId,
      null,
    );
    assert.equal(
      acceptSuggestion({ category_id: categories[0].id, confidence: 0.4 }, categories).categoryId,
      null,
    );
  });
});

describe("money", () => {
  it("treats negative amounts as spendable debits", () => {
    assert.equal(isDebit("-12.50"), true);
    assert.equal(isCredit("40.00"), true);
    assert.equal(spendAmount("-12.50"), 12.5);
  });
});

describe("gocardless ids", () => {
  it("prefers the stable internal transaction id", () => {
    assert.equal(
      providerTransactionId("acct", {
        internalTransactionId: "gc-1",
        transactionId: "bank-1",
      }),
      "gc-1",
    );
    assert.equal(merchantOf({ creditorName: "Mega Image" }), "Mega Image");
  });
});

describe("stripe webhook", () => {
  it("rejects a missing or invalid signature", () => {
    const stripe = stripeClient("sk_test_dummy");
    assert.throws(
      () => constructStripeEvent(stripe, "{}", null, "whsec_dummy"),
      (error: unknown) => error instanceof HttpError && error.status === 400,
    );
    assert.throws(
      () => constructStripeEvent(stripe, "{}", "bad", "whsec_dummy"),
      (error: unknown) => error instanceof HttpError && error.status === 400,
    );
  });
});

describe("http auth", () => {
  it("rejects user routes without a bearer token", async () => {
    process.env.DATABASE_URL ??= "postgres://example";
    process.env.NEON_AUTH_JWKS_URL ??= "https://example.test/jwks.json";
    process.env.NEON_AUTH_BASE_URL ??= "https://example.test/auth";
    process.env.STRIPE_SECRET_KEY ??= "sk_test_dummy";
    process.env.STRIPE_WEBHOOK_SECRET ??= "whsec_dummy";
    process.env.STRIPE_PRICE_ID ??= "price_dummy";
    process.env.STRIPE_SUCCESS_URL ??= "https://example.test/success";
    process.env.STRIPE_CANCEL_URL ??= "https://example.test/cancel";
    process.env.STRIPE_PORTAL_RETURN_URL ??= "https://example.test/portal";
    process.env.GOCARDLESS_SECRET_ID ??= "id";
    process.env.GOCARDLESS_SECRET_KEY ??= "key";
    process.env.GOCARDLESS_REDIRECT_URL ??= "https://example.test/bank";
    process.env.TOKEN_ENCRYPTION_KEY ??= "a".repeat(64);

    const checkout = await handler.fetch(
      new Request("https://example.test/billing/checkout", { method: "POST" }),
    );
    assert.equal(checkout.status, 401);

    const ignore = await handler.fetch(
      new Request(
        "https://example.test/banks/transactions/11111111-1111-4111-8111-111111111111/ignore",
        { method: "POST" },
      ),
    );
    assert.equal(ignore.status, 401);

    const category = await handler.fetch(
      new Request(
        "https://example.test/banks/transactions/11111111-1111-4111-8111-111111111111/category",
        { method: "POST", body: JSON.stringify({ category_id: categories[0].id }) },
      ),
    );
    assert.equal(category.status, 401);
  });
});
