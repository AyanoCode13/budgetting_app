# Premium API Neon Function

TypeScript Neon Function for Stripe Premium billing, GoCardless Bank Account Data (Romania/EU), and AI category suggestions.

The Function verifies the Neon Auth JWT on user routes. Stripe, GoCardless, the token encryption key, and AI Gateway credentials stay in Function secrets / injected Neon env. It writes against `db/migrations/011_premium_bank_sync.sql`.

## Routes

| Method | Path | Auth |
| --- | --- | --- |
| `POST` | `/billing/checkout` | Neon Auth JWT |
| `POST` | `/billing/portal` | Neon Auth JWT |
| `POST` | `/billing/webhook` | Stripe signature |
| `GET` | `/banks/institutions?country=RO` | Neon Auth JWT + Premium |
| `POST` | `/banks/connect` | Neon Auth JWT + Premium |
| `POST` | `/banks/callback` | Neon Auth JWT + Premium |
| `POST` | `/banks/sync` | Neon Auth JWT + Premium |
| `POST` | `/banks/transactions/:id/confirm` | Neon Auth JWT + Premium |
| `POST` | `/banks/transactions/:id/ignore` | Neon Auth JWT + Premium |
| `POST` | `/banks/transactions/:id/category` | Neon Auth JWT + Premium |

Debits become `spend_transactions` only after confirm. Credits stay in `bank_transactions`. Ignore marks a pending inbox row `ignored` and does not create spend. Category updates set `category_id` only to one of that user's categories. The categorizer may only suggest an existing user category; confidence below `0.7` stays pending.

## Secrets

Required Function secrets:

- `STRIPE_SECRET_KEY`
- `STRIPE_WEBHOOK_SECRET`
- `STRIPE_PRICE_ID`
- `STRIPE_SUCCESS_URL`
- `STRIPE_CANCEL_URL`
- `STRIPE_PORTAL_RETURN_URL`
- `GOCARDLESS_SECRET_ID`
- `GOCARDLESS_SECRET_KEY`
- `GOCARDLESS_REDIRECT_URL`
- `TOKEN_ENCRYPTION_KEY`

Injected by Neon when Auth, Postgres, and AI Gateway are enabled:

- `DATABASE_URL`
- `NEON_AUTH_JWKS_URL`
- `NEON_AUTH_BASE_URL`
- `NEON_AI_GATEWAY_TOKEN`
- `NEON_AI_GATEWAY_BASE_URL`

Optional config: `AI_CATEGORIZER_MODEL` (default `gpt-oss-20b`).

## Local

```bash
npm install
npm test
npm run typecheck
neon link
neon dev
```

Deploy with `neon deploy --env .env.local` after the `011` migration is applied.
