# API integration issues (live checks)

Base URL in app (local dev): `http://localhost:8000/api/v1/` — see `assets/env/.env`.  
Production: `https://bikewash.kauwatech.com/api/v1/` in `assets/env/.env.production`.

Checked: 2026-06-09 (updated after profile/OTP/FCM integration)

## Verified working (local Docker)

| Method | Path | Notes |
|--------|------|--------|
| GET | `service-stations` | List with products, operating_hours, services |
| GET | `service-stations/{id}` | Full detail |
| POST | `auth/login`, `auth/register` | Bearer token in response |
| POST | `auth/send-otp`, `auth/verify-otp` | Register + forgot-password (Mailhog locally) |
| GET | `auth/me` | Profile with avatar, vehicles, locations |
| PATCH | `auth/profile` | name, phone (10 digits), profile_picture multipart |
| POST | `auth/update-fcm-token` | FCM token storage |
| GET/POST | `vehicles`, `bookings`, `ratings`, `notifications` | Customer flows |

## Path corrections applied in app

| Old path | New path | Status |
|----------|----------|--------|
| `user/ratings` | `ratings/my-ratings` | Fixed |
| `promo-codes/validate` | `bookings/validate-promo` | Fixed |
| `PUT auth/me` | `PATCH auth/profile` | Fixed — GET `auth/me` unchanged |

## Partial / gaps

| Feature | Status |
|---------|--------|
| **Saved / favorite stations** | Backend has favorites API; VWA still uses local SharedPreferences IDs |
| **Online payments** | `payments/initiate` called; Khalti/eSewa WebView/deep-link not implemented |
| **Rewards** | Backend API exists; no VWA UI |
| **Booking slots** | Client-generated; no backend slot API |
| **Firebase push delivery** | Code complete; requires `storage/app/firebase/service-account.json` + `FIREBASE_ENABLED=true` |
| **Production OTP email** | Local Mailhog works; VPS needs real SMTP |

## Not wired in mobile app

| Area | Postman paths |
|------|----------------|
| Rewards | `rewards/balance`, `rewards/transactions`, `rewards/redeem` |
| Admin | `admin/check-role`, `admin/bookings`, `admin/bookings/{id}/status`, `admin/queue` |
| Favorites | `GET/POST/DELETE favorites` |

## API error responses (use in app toasts)

Laravel-style JSON on failed requests (401, 403, 404, 422, 5xx). The app reads these via `messageFromApiResponse` / `mapDioException`.

| Status | Typical `message` | App failure type |
|--------|-------------------|------------------|
| 401 | `Unauthenticated.` or invalid credentials | `UnauthorizedFailure` |
| 403 | Permission denied | `UnknownFailure` |
| 404 | Resource not found | `UnknownFailure` |
| 422 | Validation error; prefer `errors` field messages | `ValidationFailure` |
| 500+ | Server message when present | `ServerFailure` |

## Data model notes

- `WashStationMock` is presentation-only; filled from `ServiceStationMapper` when live.
- Profile avatar from `avatar` / `profile_picture` on user object; resolved via `resolveApiAssetUrl`.
- Phone on profile edit: exactly 10 digits (client + backend validation).

## Backend follow-ups

1. Deploy to `bikewash.kauwatech.com` with HTTPS, real SMTP, Firebase service account.
2. Wire VWA favorites API for cross-device saved stations.
3. Implement Khalti/eSewa WebView in payment flow.
4. Run `php artisan storage:link` on server for profile picture URLs.

## Firebase manual step

Place Firebase service account JSON at `bike-wash/storage/app/firebase/service-account.json` for project **`vehicle-washing-application`** (matches `lib/firebase_options.dart`). Set `FIREBASE_ENABLED=true`.
