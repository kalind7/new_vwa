# Vehicle Washing App (VWA)

VWA is a Flutter mobile application for a service-oriented vehicle washing business. The app will let users search washing stations, view station details, book washing services, pay through Nepali wallets, receive Firebase notifications, and navigate to stations using Google Maps.

## Platforms

This project targets Android and iOS only.

Current package/bundle identifier:

- Android: `com.kauwatech.vwa`
- iOS: `com.kauwatech.vwa`

## Tech Stack

- Flutter
- Provider for state management
- Dio for API integration
- Firebase Core and Firebase Messaging for notifications
- Flutter Local Notifications for foreground notifications
- Google Maps dependency plus Flutter Map/OpenStreetMap, Geolocator, and Geocoding for current static maps/location features
- Flutter Secure Storage for auth tokens
- Hive for local caching
- Khalti and eSewa integrations planned for payments

## Current Status

- Flutter project `vwa` with Android/iOS configured (`com.kauwatech.vwa`).
- Static UI (Milestones 1–5) + Dev Handoff UI complete.
- **Live API integration** on branch `editprofile-notification` with `USE_MOCK_DATA=false`.
- Auth: email/password login, register with email OTP verification, forgot-password OTP flow.
- Customer flows wired: stations, detail, vehicles, bookings, promo, COD, ratings, profile edit (PATCH + photo), notifications, FCM token.
- Firebase project: `vehicle-washing-application` (`lib/firebase_options.dart`).
- Production API target: `https://bikewash.kauwatech.com/api/v1/` (`assets/env/.env.production`).
- Backend: Laravel at `/home/kalind7/workspace/bike-wash` (Docker local stack).
- Project plan: `docs/PROJECT_PLAN.md`, handoff: `SUMMARY.md`, session log: `chat_summary.md`.

## Running Locally

List available devices:

```bash
flutter devices
```

### API environment

Default [`assets/env/.env`](assets/env/.env) points at the local bike-wash backend:

```
API_BASE_URL=http://localhost:8000/api/v1/
```

Profiles:

| Target | Env file or override |
|--------|----------------------|
| iOS Simulator / same machine | `assets/env/.env` (localhost) |
| Android emulator | `assets/env/.env.android_emulator` via `--dart-define=ENV_FILE=assets/env/.env.android_emulator` |
| Physical device (same Wi‑Fi) | `--dart-define=API_BASE_URL=http://<HOST_LAN_IP>:8000/api/v1/` |
| Production | `assets/env/.env.production` → `https://bikewash.kauwatech.com/api/v1/` |

Start local backend: `cd /home/kalind7/workspace/bike-wash && make up`

| Local service | URL |
|---------------|-----|
| API | http://localhost:8000/api/v1/ |
| Admin | http://localhost:8000/admin |
| OTP emails (Mailhog) | http://localhost:8025 |

Run on the connected Android phone (physical device needs LAN IP):

```bash
flutter run -d OJUSLVIVT4BE75JZ
```

Do not run on Linux for this project.

## Verification

After feature integrations, use:

```bash
flutter analyze
flutter test
```

The assistant must not build APK/IPA files unless explicitly requested. The user explicitly allowed an Android runtime smoke check after Milestone 3.
