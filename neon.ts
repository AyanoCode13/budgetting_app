import { defineConfig } from "@neon/config/v1";

export default defineConfig({
  auth: true,
  dataApi: true,
  aiGateway: true,
  functions: {
    budgetapi: {
      name: "budget premium api",
      source: "src/index.ts",
      env: {
        STRIPE_PUBLISHABLE_KEY: {
          value: process.env.STRIPE_PUBLISHABLE_KEY,
          required: false,
        },
        STRIPE_SECRET_KEY: {
          value: process.env.STRIPE_SECRET_KEY,
          required: false,
        },
        STRIPE_WEBHOOK_SECRET: {
          value: process.env.STRIPE_WEBHOOK_SECRET,
          required: false,
        },
        STRIPE_PRICE_ID: {
          value: process.env.STRIPE_PRICE_ID,
          required: false,
        },
        GOCARDLESS_SECRET_ID: {
          value: process.env.GOCARDLESS_SECRET_ID,
          required: false,
        },
        GOCARDLESS_SECRET_KEY: {
          value: process.env.GOCARDLESS_SECRET_KEY,
          required: false,
        },
        PUBLIC_BASE_URL: {
          value: process.env.PUBLIC_BASE_URL,
          required: false,
        },
        CATEGORIZER_MODEL: {
          value: process.env.CATEGORIZER_MODEL ?? "gpt-4o-mini",
          required: false,
        },
      },
    },
  },
});
