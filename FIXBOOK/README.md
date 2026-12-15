# FixBook

FixBook is a custom PHP MVC home-repair booking application based on the supplied MariaDB schema. It includes the source app's service catalog, customer/provider accounts, appointments, status updates, provider profiles, profile photos, and customer reviews. It also retains provider service-category management and private expense tracking.

## Setup

1. Import [database/fixbook.sql](./database/fixbook.sql) in phpMyAdmin (or run it with the MySQL/MariaDB client). It creates the `fixbook` database, all application tables, and the default service categories.
2. Confirm PHP has `PDO` and `pdo_mysql` enabled.
3. Edit `.env` to match your local MariaDB connection settings.
4. Open the project through Apache (for example, `http://localhost/FIXBOOK/`).

The app also ensures the `expenses` and `api_tokens` tables exist when it starts. Provider profile photos are stored in `uploads/profile-pictures/`; these uploads are excluded from Git. `.env` is also ignored by Git; use `.env.example` as the configuration template.

## Pages

- `index.php?route=/`: public services catalog with provider availability, ratings, and profiles.
- `index.php?route=/login` and `index.php?route=/register`: customer/provider authentication.
- `index.php?route=/dashboard`: booking history, provider request management, profile summary, and review status.
- `index.php?route=/booking&provider=...`: customer appointment requests with date/time and payment selection.
- `index.php?route=/customer` and `index.php?route=/provider-info`: account profile management.
- `index.php?route=/provider&provider=...`: provider profile and customer reviews.
- `index.php?route=/review&booking=...`: customer feedback for completed bookings.
- `index.php?route=/picture`: profile photo upload.
- `index.php?route=/categories`: providers can create, rename, and remove service categories.
- `index.php?route=/expenses`: providers can add, edit, and remove their own expenses, assign an optional service category, and view their total.

Provider registration is enabled because the supplied schema has `customer` and `provider` roles but no administrator role; category management is therefore available to signed-in providers.

## Flutter API

The versioned JSON API supports mobile authentication, catalog/provider browsing, bookings, profiles, reviews, provider category management, and expenses. See [API.md](./API.md) for routes, authorization, payloads, and response format. API access tokens are stored hashed in `api_tokens` and expire according to `API_TOKEN_TTL_DAYS`.

The Android/iOS Flutter client is in [MOBILEAPP](./MOBILEAPP/README.md).
