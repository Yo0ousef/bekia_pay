# Bekia Pay

A Flutter app for a points-based marketplace. Customers browse products and offers, spend points on
orders, follow and cancel their orders, subscribe to plans, and keep favourites and recyclable
materials. Arabic and English, with RTL support.

## Features

| Area         | What it does                                                      |
|--------------|-------------------------------------------------------------------|
| Onboarding   | First-run intro screens                                           |
| Auth         | Sign in, sign up, forgot password                                 |
| Gate         | Entry point that decides where a signed-in user lands             |
| Home         | Offers list, offer details, bottom navigation                     |
| Shop         | Product catalogue                                                 |
| Cart         | Add, update quantity, remove, clear, checkout                     |
| Orders       | Place an order with points, order details, cancel a pending order |
| Subscription | Plans, subscribe (cash on delivery), cancel a pending request     |
| Materials    | Recyclable materials and their point values                       |
| Favourites   | Save and remove products                                          |
| Profile      | Edit profile, change password, theme, language, sign out          |

## Tech stack

- **Flutter / Dart**: Dart 3.13.1 or newer per `pubspec.yaml`, latest stable Flutter (CI pins
  `channel: stable`). `material_ui` needs Flutter 3.47+.
- **State management**: `flutter_bloc` (Cubits and Blocs) with `freezed` states
- **Dependency injection**: `get_it`
- **Backend**: Supabase (Postgres, Auth, RPC functions)
- **Local storage**: `shared_preferences`
- **Error handling**: `dartz` `Either` with typed failures
- **Localization**: `easy_localization`, English and Arabic, generated key classes
- **Navigation**: named routes resolved in a single `AppRouter` switch
- **Lints**: `flutter_lints`
- **Tests**: `flutter_test`, `bloc_test`, `mocktail`

## Architecture

Feature-first. Every feature is split into three layers:

```
data/         remote data sources, models, repository implementations
domain/       entities, repository interfaces, use cases
presentation/ cubits, views, widgets
```

- The **presentation** layer talks to **use cases**, never to data sources.
- **Repositories** are interfaces in `domain/`, implemented in `data/`, and bound in
  `lib/app/dependency_injection/`.
- **Use cases** hold the business rules (validation, merging cart items, delegating to the payment
  service).
- Cross-cutting pieces live in `lib/core/` (services, shared widgets, validators, extensions) and
  `lib/app/` (router, DI, theming).

```
lib/
  app/
    dependency_injection/   get_it setup
    router/                 AppRoutes enum + AppRouter switch
    theming/                colours, typography
  core/
    config/                 AppConfig (compile-time environment values)
    services/               database, payment, shared_preferences
    shared/                 shared widgets, logic, data
    utils/                  extensions, translations
  features/
    auth/ cart/ chat/ error/ favourites/ gate/ home/ materials/
    offer_details/ on_boarding/ options/ orders/ shop/ subscription/
test/
  features/                 use case and cubit tests per feature
supabase/
  migrations/               SQL functions, constraints and triggers
  DB_NOTES.md               how the order flow behaves under concurrency
```

## Getting started

**Prerequisites**

- Flutter (latest stable) and Dart 3.13.1+
- A Supabase project with the migrations in `supabase/migrations/` applied

**1. Clone and install**

```bash
git clone https://github.com/Yo0ousef/bekia_pay.git
cd bekia_pay
flutter pub get
```

**2. Add your environment values**

```bash
cp dart_defines/example.json dart_defines/dev.json
```

Fill in `dart_defines/dev.json` from your Supabase project (Project Settings > API):

```json
{
  "SUPABASE_URL": "",
  "SUPABASE_ANON_KEY": ""
}
```

`dart_defines/dev.json` is gitignored. Only `example.json`, with empty strings, is committed.

**3. Run**

```bash
flutter run --dart-define-from-file=dart_defines/dev.json
```

## Configuration

`lib/core/config/app_config.dart` reads both values at compile time with `String.fromEnvironment`,
and `AppConfig.assertConfigured()` fails fast with a message naming the command above if either is
missing.

The anon key is designed to ship inside the app: anyone can extract it. The security boundary is *
*Row Level Security** in Postgres, not the key. The app never holds a `service_role` key.

## Database

All order logic lives in Postgres, not in the client. The migrations are the source of truth:

| Migration                                                      | Purpose                                                                                |
|----------------------------------------------------------------|----------------------------------------------------------------------------------------|
| `20261124000000_allow_pending_user_subscriptions.sql`          | Allows a pending subscription row                                                      |
| `20261124000001_enforce_one_current_subscription_per_user.sql` | Trigger with a per-user advisory lock, so a user cannot hold two current subscriptions |
| `20261129000000_create_order_function.sql`                     | `create_order` function                                                                |
| `20261129000001_cancel_order_and_delete_function.sql`          | `cancel_order_and_delete` function                                                     |
| `20261129000002_order_db_hardening.sql`                        | Non-negative points and stock constraints, and function grants                         |

**RPCs used by the app**

| Function                  | Parameters                                         | Returns           |
|---------------------------|----------------------------------------------------|-------------------|
| `create_order`            | `p_items jsonb`: array of `{product_id, quantity}` | order id (`uuid`) |
| `cancel_order_and_delete` | `p_order_id uuid`                                  | `void`            |

**Rules enforced in the database**

- `create_order` locks the user's profile row, then locks products in UUID order, checks stock while
  holding the lock, prices every line from the database, inserts the order and its items, and debits
  points in one transaction.
- `cancel_order_and_delete` locks the order row for the calling user (`auth.uid()`), restores stock,
  refunds points and deletes the order. A second concurrent cancel finds no row and fails, so points
  cannot be refunded twice.
- Both functions are `security definer` with `set search_path to ''`, and execute is granted to
  `authenticated` only.
- Cancellation is blocked on or after the 25th of each month (Africa/Cairo).

Apply them with the Supabase CLI (`supabase db push`) or by pasting each file into the SQL editor in
filename order. See `supabase/DB_NOTES.md` for the concurrency walkthrough.

## Tests

```bash
flutter test
```

93 tests, all passing. Coverage today:

| Feature                        | Covered                                                         |
|--------------------------------|-----------------------------------------------------------------|
| auth                           | sign-in use case, sign-in and sign-up cubits                    |
| orders                         | place, cancel, get orders use cases, including input validation |
| subscription                   | three use cases and the cubit, including a double tap on pay    |
| cart                           | four use cases, including quantity merging                      |
| favourites                     | add, remove, get ids                                            |
| home, materials, shop, options | use cases                                                       |

Not yet covered: repositories, widgets and integration tests. Those come with the widget and
integration work in the plan.

## Continuous integration

`.github/workflows/ci.yml` runs on every push and pull request to `master`:

1. `flutter pub get`
2. `flutter analyze --no-fatal-infos`
3. `flutter test`

`--no-fatal-infos` is a documented exception: `phone_text_field` 2.0.0 is unmaintained and still
built on the pre-`material_ui` library, which forces the old `package:flutter/material.dart` import
in two files. The flag goes away when that field is replaced by an in-house widget.

## Known gaps

- `phone_text_field` is unmaintained; replacement planned.
- RLS policies are not in version control yet.
- No flavors (dev/prod) and no crash reporting yet.
- Payment supports cash on delivery only.


