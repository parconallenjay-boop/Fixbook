# FixBook REST API v1

The API is mounted at `/api/v1` and uses the existing MariaDB database. Under XAMPP, the base URL is typically `http://<server>/FIXBOOK/api/v1`. The PHP development server does not read `.htaccess`; for local smoke tests use `api.php?path=/api/v1/...`.

## Response format

Every response uses the same JSON envelope:

```json
{
  "success": true,
  "data": {},
  "message": "OK",
  "errors": {}
}
```

Errors set `success` to `false`, `data` to `null`, include a human-readable `message`, and provide field errors in `errors` when applicable. Validation failures use HTTP `422`; malformed requests `400`; missing/expired authentication `401`; role restrictions `403`; missing records `404`; duplicate/conflicting operations `409`; unsupported methods `405`.

Protected endpoints require `Authorization: Bearer <access_token>`. Tokens are random, stored only as SHA-256 hashes, expire after `API_TOKEN_TTL_DAYS` (default 30), and are revoked by logout. Send JSON bodies with `Content-Type: application/json`. The profile-photo endpoint accepts `multipart/form-data` with a `photo` field.

## Endpoints

| Method | Endpoint | Access | Purpose |
|---|---|---|---|
| POST | `/auth/register` | Public | Create customer/provider account and issue a token |
| POST | `/auth/login` | Public | Verify credentials and issue a token |
| POST | `/auth/logout` | Bearer | Revoke the current token |
| GET | `/auth/me` | Bearer | Return the signed-in user |
| GET | `/services` | Public | List service categories |
| POST | `/services` | Provider | Create a service category |
| PUT | `/services/{id}` | Provider | Rename a category; updates providers assigned to it |
| DELETE | `/services/{id}` | Provider | Delete an unused category |
| GET | `/providers?service=Plumbing` | Public | List provider cards; `service` is optional |
| GET | `/providers/{email}` | Customer | Provider profile |
| GET | `/providers/{email}/reviews` | Customer | Provider's ratings and reviews |
| GET | `/dashboard` | Bearer | Booking counts, bookings, and provider feedback summary |
| GET | `/bookings` | Bearer | List the signed-in user's bookings/requests |
| POST | `/bookings` | Customer | Request an appointment |
| GET | `/bookings/{id}` | Booking participant | Read one owned booking |
| PATCH | `/bookings/{id}/status` | Provider | Set `pending`, `accepted`, `rejected`, `completed`, or `cancelled` |
| POST | `/bookings/{id}/reviews` | Customer | Review an owned completed booking once |
| GET | `/profile` | Bearer | Read the signed-in user's profile |
| PATCH | `/profile/customer` | Customer | Update name, age, address, phone, and occupation |
| PATCH | `/profile/provider` | Provider | Update address, phone, and experience |
| POST | `/profile/photo` | Bearer | Upload a JPG, PNG, or WebP profile photo (max 3 MB) |
| GET | `/expenses` | Provider | List own expenses and total |
| POST | `/expenses` | Provider | Create an expense |
| GET | `/expenses/{id}` | Expense owner | Read one own expense |
| PUT | `/expenses/{id}` | Expense owner | Update an own expense |
| DELETE | `/expenses/{id}` | Expense owner | Delete an own expense |

Category deletion returns `409` while a provider still offers that category. Expenses reference `services`; deleting an unused category leaves its existing expenses intact and uncategorized.

## Request examples

Register or log in with JSON fields. Registration accepts `name`, `email`, `password`, `role`, `address`, `phone`, and role-specific fields: customers provide `age` and `occupation`; providers provide a category `service`.

```json
{
  "email": "customer@example.com",
  "password": "your-password"
}
```

Successful authentication returns `data.access_token`, `data.token_type` (`Bearer`), `data.expires_at`, and `data.user`. Booking creation accepts `provider_email`, `appointment_date` (`YYYY-MM-DD`), `appointment_time` (`HH:MM`), `service_location`, `description`, and `payment_method` (`GCash` or `Cash`). Expense amounts are PHP decimals with up to two fractional digits.

For Flutter, use the API base URL reachable from the device/emulator (not the device's `localhost`), store the returned bearer token securely, and send it on protected requests. `profile_picture_url` is returned as an absolute URL derived from the request host; set `APP_URL` in `.env` when the service is behind a proxy or must publish a canonical media URL.
