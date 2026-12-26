import { defineConfig } from "@neon/config/v1";

export default defineConfig({
  auth: true,
  dataApi: true,
  aiGateway: true,
  functions: {
    premiumapi: {
      name: "premium billing banks ai",
      source: "functions/premiumapi/index.ts",
      env: {
        STRIPE_SECRET_KEY: { value: process.env.STRIPE_SECRET_KEY, required: true },
        STRIPE_WEBHOOK_SECRET: {
          value: process.env.STRIPE_WEBHOOK_SECRET,
          required: true,
        },
        STRIPE_PRICE_ID: { value: process.env.STRIPE_PRICE_ID, required: true },
        STRIPE_SUCCESS_URL: {
          value: process.env.STRIPE_SUCCESS_URL,
          required: true,
        },
        STRIPE_CANCEL_URL: { value: process.env.STRIPE_CANCEL_URL, required: true },
        STRIPE_PORTAL_RETURN_URL: {
          value: process.env.STRIPE_PORTAL_RETURN_URL,
          required: true,
        },
        GOCARDLESS_SECRET_ID: {
          value: process.env.GOCARDLESS_SECRET_ID,
          required: true,
        },
        GOCARDLESS_SECRET_KEY: {
          value: process.env.GOCARDLESS_SECRET_KEY,
          required: true,
        },
        GOCARDLESS_REDIRECT_URL: {
          value: process.env.GOCARDLESS_REDIRECT_URL,
          required: true,
        },
        TOKEN_ENCRYPTION_KEY: {
          value: process.env.TOKEN_ENCRYPTION_KEY,
          required: true,
        },
        AI_CATEGORIZER_MODEL: {
          value: process.env.AI_CATEGORIZER_MODEL ?? "gpt-oss-20b",
          required: false,
          type: "config",
        },
      },
    },
  },
});
