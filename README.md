# Budget

Flutter budgeting app backed by **Neon Postgres** (Data API + Managed Auth).

Set monthly income sources and recurring expenses with categories/subcategories and cadences (weekly, monthly, yearly, …). The home screen normalizes everything to a monthly “left to spend” figure.

## Stack

- Flutter (Android / iOS / web)
- Neon Postgres
- Neon Data API (PostgREST-compatible HTTPS)
- Neon Auth (Managed Better Auth, email/password)
- Row Level Security per user

The mobile app never opens a Postgres connection. It talks HTTPS with a JWT.

## Neon setup

1. Create a Neon project on **Postgres 18 or earlier** (Data API requirement).
2. In the console: **Postgres database → Data API**
   - Enable **Managed Better Auth**
   - Grant public schema access (or apply the `GRANT`s from the migration)
   - Enable the Data API
3. Run the SQL in [`db/migrations/001_init.sql`](db/migrations/001_init.sql) in the Neon SQL Editor.
4. Click **Refresh schema cache** on the Data API page.
5. Copy:
   - **Data API URL** (ends with `/rest/v1`)
   - **Auth URL** (ends with `/auth`)

## Run the app

```bash
flutter pub get

# Option A: copy tool/local.env.example → tool/local.env, then:
.\tool\run_local.ps1

# Option B: pass defines directly
flutter run \
  --dart-define=NEON_DATA_API_URL=https://YOUR_ENDPOINT.apirest.../neondb/rest/v1 \
  --dart-define=NEON_AUTH_URL=https://YOUR_ENDPOINT.neonauth.../neondb/auth
```

Replace the URLs with the values from your Neon console. Keep `tool/local.env` gitignored (never commit `DATABASE_URL` passwords).

### IDE run configs

Use the gitignored `.vscode/launch.json` “budgeting_app (Neon)” config, or add the same `--dart-define` values yourself.

## Features (v1)

- Email sign up / sign in / sign out
- Income sources with cadence
- Categories + subcategories (seeded on first login)
- Expenses with category, cadence, optional notes
- Home dashboard: income, expenses, remaining, category breakdown
- Month switcher (one-time items apply only to their month)

### Cadence → monthly

| Cadence   | Factor   |
|-----------|----------|
| weekly    | × 52/12  |
| biweekly  | × 26/12  |
| monthly   | × 1      |
| quarterly | ÷ 3      |
| yearly    | ÷ 12     |
| one_time  | that month only |

## Localization

- Languages: English, Romanian, German, French (+ system default)
- Currencies: EUR, USD, GBP, RON, CHF, PLN, CAD, AUD (default EUR)
- Change under **More → Settings** (persisted with SharedPreferences)

ARB sources live in `lib/l10n/`. Run `flutter gen-l10n` after editing them.

## Architecture (MVVM)

```
Model       domain/ + data/ repositories
ViewModel   features/*/view_model/  (Riverpod StateNotifiers + UI state)
View        features/*/view/        (widgets bind to ViewModel only)
DI          di/providers.dart
```

Views never call repositories directly. ViewModels own presentation state and commands; Models own persistence and domain math.

## Project layout

```
db/migrations/     Neon SQL (schema + RLS)
lib/
  config/          dart-define env
  di/              repository providers
  data/            Auth + Data API clients, repositories
  domain/          models + budget math
  features/*/view_model/
  features/*/view/
  widgets/         shared UI
```

## Tests

```bash
flutter test
```

## Notes

- JWTs from Neon Auth expire in ~15 minutes; the app refreshes via `/get-session` using the stored session cookie value.
- If schema changes, refresh the Data API schema cache again.
- Out of scope for v1: bank sync, receipts, multi-currency FX, shared households.
