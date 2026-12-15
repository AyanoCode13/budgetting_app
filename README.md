# Budget

Flutter budgeting app backed by **Neon Postgres** (Data API + Managed Auth).

Set monthly income sources and recurring expenses with categories/subcategories and cadences (weekly, monthly, yearly, …). The home screen normalizes everything to a monthly “left to spend” figure.

Sign in with **email/password** or **Google**. Row-level security scopes data to `auth.user_id()` from the Neon Auth JWT.

## Stack

- Flutter (Android / iOS / web)
- Neon Postgres
- Neon Data API (PostgREST-compatible HTTPS)
- Neon Managed Better Auth (email + Google)
- RLS policies for authenticated users

The mobile app never opens a Postgres connection.

## Neon setup

1. Create a Neon project on **Postgres 18 or earlier** (Data API requirement).
2. Enable **Auth** and **Data API** (grant public schema access).
3. Run SQL migrations in order:
   - [`db/migrations/001_init.sql`](db/migrations/001_init.sql)
   - If you previously applied anonymous access, also run [`db/migrations/003_revoke_anonymous_access.sql`](db/migrations/003_revoke_anonymous_access.sql)
   - [`db/migrations/004_category_budgets.sql`](db/migrations/004_category_budgets.sql)
   - [`db/migrations/005_expense_reminders.sql`](db/migrations/005_expense_reminders.sql)
   - [`db/migrations/006_income_categories.sql`](db/migrations/006_income_categories.sql)
   - [`db/migrations/006_saving_goals.sql`](db/migrations/006_saving_goals.sql)
4. Click **Refresh schema cache** on the Data API page.
5. Copy:
   - **Data API URL** (ends with `/rest/v1`) → `NEON_DATA_API_URL`
   - **Auth URL** (ends with `/auth`) → `NEON_AUTH_URL`

### Google sign-in

1. In [Google Cloud Console](https://console.cloud.google.com/apis/credentials), create an OAuth **Web** client ID.
2. Under **Authorized redirect URIs**, add Neon’s callback (from Neon Console → Auth → OAuth → Google), shaped like:
   `{NEON_AUTH_URL}/callback/google`
3. Under **Authorized JavaScript origins**, add your app origins (e.g. `http://localhost:xxxx` for Flutter web).
4. In Neon Console → **Auth → OAuth providers**, add/configure **Google** with that Client ID and Client Secret (replace shared keys for production).
5. Put the same Web Client ID in `tool/local.env` as `GOOGLE_CLIENT_ID`.

Email/password works without Google setup. Google requires `GOOGLE_CLIENT_ID` matching Neon’s configured client.

## Run the app

```bash
flutter pub get

# Option A: copy tool/local.env.example → tool/local.env, then:
.\tool\run_local.ps1

# Option B: pass defines directly
flutter run \
  --dart-define=NEON_DATA_API_URL=https://YOUR_ENDPOINT.apirest.../neondb/rest/v1 \
  --dart-define=NEON_AUTH_URL=https://YOUR_ENDPOINT.neonauth.../neondb/auth \
  --dart-define=GOOGLE_CLIENT_ID=xxxxx.apps.googleusercontent.com
```

Keep `tool/local.env` gitignored (never commit `DATABASE_URL` passwords).

### IDE run configs

Add the same `--dart-define=...` values to your Run/Debug configuration.

## Features (v1)

- Email/password + Google authentication
- Income sources with cadence and income categories (Salary, Dividends, …)
- Expense categories + subcategories (seeded on first sign-in)
- Monthly budget caps per top-level category (unspent rolls to next month)
- Expenses with category, cadence, optional notes (the plan)
- Actual spend log vs the plan (tracker: variance + left after actual)
- Saving goals with periodic contributions (reduces “left to spend” on the home dashboard)
- Time-sensitive payment reminders (lead time + local notifications; in-app “Due soon”)
- Home dashboard: income, expenses, remaining, category breakdown vs budget
- Home charts: 6-month income/expense trend + category pie/bar
- Android home-screen widget for “Left to spend”
- Month switcher (one-time items apply only to their month)
- Language + currency settings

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

## Home-screen widget (Android)

1. Open the app once while signed in so it can compute this month’s remaining.
2. On the Android home screen: long-press → Widgets → **budgeting_app** → **Left to spend**.
3. The widget updates when the Home tab recomputes (month change, pull-to-refresh, data edits). Tap it to open the app.

iOS WidgetKit support needs an Xcode Widget Extension named `LeftToSpendWidget` (App Group + `home_widget`); data is already written from Flutter when running on iOS.

## Actual vs planned

1. Apply migration `007_spend_transactions.sql` and refresh the Data API schema cache.
2. Under **More → Actual spend**, log real purchases (amount, category, date; optionally link a planned expense).
3. Home shows **Actual vs planned** (actual total, variance, left after actual) and per-category planned · actual lines.
4. Expense templates stay the plan; the spend log is the tracker.

## Payment reminders

1. Apply migration `005_expense_reminders.sql` and refresh the Data API schema cache.
2. On Android/iOS, allow notifications under **More → Settings** (or when enabling a time-sensitive expense).
3. Edit an expense → enable **Time sensitive** → choose lead time and due day (or series start for weekly/biweekly).
4. Home shows a **Due soon** list; the OS schedules a local notification at 09:00 on the remind day.

Web builds show the in-app list only (no OS scheduling).

## Notes

- Out of scope for v1: bank sync, receipts, multi-currency FX, shared households.
