# Budget Planner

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
   - [`db/migrations/007_spend_transactions.sql`](db/migrations/007_spend_transactions.sql)
   - [`db/migrations/008_saving_contributions.sql`](db/migrations/008_saving_contributions.sql)
   - [`db/migrations/009_spend_receipt_path.sql`](db/migrations/009_spend_receipt_path.sql)
   - [`db/migrations/010_category_icon.sql`](db/migrations/010_category_icon.sql)
   - [`db/migrations/011_premium_bank_sync.sql`](db/migrations/011_premium_bank_sync.sql)
   - [`db/migrations/012_bills_category.sql`](db/migrations/012_bills_category.sql)
4. **Refresh the Data API schema cache** on every branch that serves the app (including **production**). Until you do, new tables/columns are invisible to the REST API (`PGRST205` / missing relation).
   - Neon Console → **Postgres** → **Data API** → **Refresh schema cache**
   - Or run [`tool/refresh_neon_schema_cache.ps1`](tool/refresh_neon_schema_cache.ps1) with `NEON_API_KEY` / project / branch set in `tool/local.env`
5. Copy:
   - **Data API URL** (ends with `/rest/v1`) → `NEON_DATA_API_URL`
   - **Auth URL** (ends with `/auth`) → `NEON_AUTH_URL`

### Google sign-in

1. In [Google Cloud Console](https://console.cloud.google.com/apis/credentials), create an OAuth **Web** client ID.
2. Under **Authorized redirect URIs**, add Neon’s callback (from Neon Console → Auth → OAuth → Google), shaped like:
   `{NEON_AUTH_URL}/callback/google`
3. Under **Authorized JavaScript origins**, add your app origins (e.g. `http://localhost:xxxx` for Flutter web).
4. In Neon Console → **Auth → OAuth providers**, add/configure **Google** with that Client ID and Client Secret (replace shared keys for production).
5. Put the same Web Client ID in `tool/local.env` as `GOOGLE_CLIENT_ID` (secret stays in Neon only).
6. **Also create an OAuth Android client** (required for `google_sign_in` on device; missing SHA-1 shows as `[16] Account reauth failed`):
   - Application type: **Android**
   - Package name: `com.budgeting.budget_planner`
   - SHA-1 (debug keystore): run  
     `keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android`  
     and paste the **SHA1** value (colons included is fine).

Email/password works without Google setup. Google requires the Web `GOOGLE_CLIENT_ID` matching Neon’s configured client, plus the Android client for native sign-in.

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

### Play internal testing

Release builds are signed with the upload key in `android/key.properties` and `android/upload-keystore.jks`. Both files stay gitignored. A release build fails if `android/key.properties` is missing.

```bash
flutter build appbundle --release \
  --dart-define=NEON_DATA_API_URL=https://YOUR_ENDPOINT.apirest.../neondb/rest/v1 \
  --dart-define=NEON_AUTH_URL=https://YOUR_ENDPOINT.neonauth.../neondb/auth \
  --dart-define=GOOGLE_CLIENT_ID=xxxxx.apps.googleusercontent.com
```

Upload `build/app/outputs/bundle/release/app-release.aab` in Play Console under **Testing → Internal testing**. Keep the upload keystore: later Play updates must use the same key. Google Sign-In on the Play build needs an Android OAuth client for package `com.budgeting.budget_planner` and the upload certificate SHA-1.

### IDE run configs

Add the same `--dart-define=...` values to your Run/Debug configuration.

## Features (v1)

- Email/password + Google authentication
- Income sources with cadence and income categories (Salary, Dividends, …)
- Expense categories + subcategories (seeded on first sign-in)
- Monthly budget caps per top-level category (unspent rolls to next month; default from actual spend, toggle in Settings)
- Expenses with category, cadence, optional notes (the plan)
- Actual spend log vs the plan (tracker: variance + left after actual)
- Optimistic spend creates (SharedPreferences outbox + client UUIDs; sync on resume/connectivity)
- Receipt photo on actual spend (device-only file + `receipt_path` on the row; scan/OCR prefills amount; remove clears the file; deleting spend or linked planned expense cleans up images)
- Mark as paid on Due soon (one-tap linked spend; hides that occurrence)
- Export CSV of actual spend (month or year) from Settings for taxes/spreadsheets
- Full JSON backup / restore (all entities + settings; upsert-by-id merge; no new DB tables)
- Saving goals with planned periodic amounts, logged contributions, and % progress to target
- Time-sensitive payment reminders (lead time + local notifications; in-app “Due soon”)
- Home dashboard: income, expenses, remaining, category breakdown vs budget
- Home charts: 6-month income/expense trend + category pie/bar
- Home-screen widget for “Left to spend” (Android + iOS WidgetKit)
- Month switcher (one-time items apply only to their month)
- Language, currency, and theme (system / light / dark) settings
- App lock (local PIN + optional biometrics on resume; Neon auth unchanged)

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

Core entity lists (income, categories, expenses, savings) use **SharedPreferences snapshots** plus Riverpod `keepAlive` (soft 5‑minute refresh) so tab switches stay warm and a cold start can fall back offline after the first successful fetch. Writes stay online-first; snapshots refresh after a successful `list()`. Spend logging has its own optimistic outbox (see Features).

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

## Home-screen widget

Flutter writes `left_to_spend_*` via `home_widget`. Open the app once while signed in so Home can sync the remaining amount; the widget refreshes when Home recomputes.

### Android

Long-press the home screen → Widgets → **Budget Planner** → **Left to spend**.

### iOS (WidgetKit)

Sources live under `ios/LeftToSpendWidget/` (kind `LeftToSpendWidget`), embedded by the Runner target.

1. In [Apple Developer](https://developer.apple.com/account/) (or Xcode → Signing & Capabilities), enable the **App Group** `group.com.budgeting.budgetPlanner` on both **Runner** and **LeftToSpendWidgetExtension**.
2. Open `ios/Runner.xcworkspace` in Xcode, select your team for both targets, then run on a device/simulator.
3. Add the widget: long-press home screen → **Edit** → **Add Widget** → **Left to spend**.

Entitlements: `ios/Runner/Runner.entitlements` and `ios/LeftToSpendWidgetExtension.entitlements`.

## Actual vs planned

1. Apply migration [`007_spend_transactions.sql`](db/migrations/007_spend_transactions.sql) on your **production** (and other live) Neon branch.
2. **Required in prod:** refresh the Data API schema cache on that same branch (Console **Refresh schema cache**, or `.\tool\refresh_neon_schema_cache.ps1`). Skipping this leaves spend logging broken even though SQL applied.
3. Under **More → Actual spend**, log real purchases (amount, category, date; optionally link a planned expense).
4. Home shows **Actual vs planned** (actual total, variance, left after actual) and per-category planned · actual lines.
5. Expense templates stay the plan; the spend log is the tracker.
6. Quick log: Home **Log spend** FAB, or the receipt icon on an expense / Due soon row (prefills amount, category, and link).

## Category budget rollover

This is available on the free plan. Each top-level category keeps its monthly cap. Unused budget is added to that same category next month, then the category's spend resets to zero. Overspend does not create a negative carry.

Under **More → Settings**, **Roll budgets from actual spend** (on by default) computes unspent envelopes from logged spend. Turn it off to roll from planned expense templates instead. Confirmed Premium bank debits count as logged spend.

## Savings progress

1. Apply migration `008_saving_contributions.sql`, then refresh the Data API schema cache on **production** (and every branch with Data API).
2. Under **More → Savings**, create a goal with an optional target amount.
3. Tap **+** on a goal to log a contribution (defaults to the planned period amount).
4. The list shows contributed total, % of target, a progress bar, and recent contribution history.

## Payment reminders

1. Apply migration `005_expense_reminders.sql`, then refresh the Data API schema cache on **production** (and every branch with Data API).
2. On Android/iOS, allow notifications under **More → Settings** (or when enabling a time-sensitive expense).
3. Edit an expense → enable **Time sensitive** → choose lead time and due day (or series start for weekly/biweekly).
4. Home shows a **Due soon** list; the OS schedules a local notification at 09:00 on the remind day.

Web builds show the in-app list only (no OS scheduling).

## Notes

- Premium (optional): Stripe Checkout subscription, GoCardless bank connect for Romania/EU, and AI category suggestions. Confirming a debit writes a normal spend row. Category leftover rollover stays available on the free plan.
- Out of scope for v1: multi-currency FX, shared households. Receipt images are device-local (not synced via Neon).

## Premium bank sync

1. Apply [`db/migrations/011_premium_bank_sync.sql`](db/migrations/011_premium_bank_sync.sql) and refresh the Data API schema cache.
2. Deploy the Neon Function in `src/` (`budgetapi`) with Stripe, GoCardless, and `PUBLIC_BASE_URL` secrets.
3. Pass `NEON_FUNCTION_URL` as a `--dart-define`.
4. Free users keep manual spend logging. Premium users open **More → Premium** to upgrade, connect a bank, sync, and confirm imported debits.
