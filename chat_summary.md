# VWA Chat Summary

## Project Snapshot

- Project: Vehicle Washing App (VWA), a Flutter app for Android and iOS.
- Workspace: `/home/kalind7/visual_studio_projects/new_vwa/VWA`.
- Backend: `/home/kalind7/workspace/bike-wash` (Laravel, Docker).
- Package/bundle ID: `com.kauwatech.vwa`.
- Preferred Android test device: `M2006C3LI`, device ID `OJUSLVIVT4BE75JZ`.
- Run command: `flutter run -d OJUSLVIVT4BE75JZ`.
- Do not build APK/IPA unless explicitly requested.
- **Current branch:** `editprofile-notification`.
- Static Figma UI + Dev Handoff UI complete; customer API golden path wired locally.

## Figma Context

- Figma project: `Bike-wash`.
- File key: `16x5FR5xF6mJQ550ZNbMmU`.
- Starting node: `7:3`; Dev Handoff canvas `7:4`.

## Branches And Remote

- `main`: initial project baseline.
- `authentication-fixes`, `phase-4-main-shell`, `phase-5-static-flow`: static UI milestones.
- `Api-integration`: bulk API wiring.
- **`editprofile-notification`**: profile PATCH, OTP flows, Firebase push, edit profile UX fixes.
- Remote origin: `https://github.com/kalind7/new_vwa.git`.
- Do not commit unless the user explicitly asks.

---

## Session: Integration Status Audit (Jun 2026)

Audited VWA vs bike-wash backend. Plan docs were stale (said batches 3–11 not started). Code reality: most customer APIs wired when `USE_MOCK_DATA=false`.

**Done:** auth, home stations, station detail, vehicles, bookings, promo, COD, ratings, notifications list, FCM token register.

**Partial:** online wallet WebView, favorites (local only), rewards UI, client-side slots, Firebase push (needs service account JSON).

**Deferred/future:** phone OTP login (SMS env prepared; email login kept).

---

## Session: Profile, OTP, Firebase Integration

### Backend (bike-wash)

- **PATCH `/api/v1/auth/profile`** — name, phone (10 digits), profile picture (multipart). GET `/auth/me` unchanged; avatar in response.
- **OTP/SMTP** — register verify + forgot-password via email OTP; Mailhog locally (`http://localhost:8025`); honest errors on mail failure.
- **SMS placeholder** — `config/sms.php` + env vars for future phone OTP.
- **Firebase** — `config/firebase.php`, `kreait/firebase-php`, project `vehicle-washing-application` aligned with `lib/firebase_options.dart`.
- **Push triggers** — register, first vehicle, promo, slot booked, status change, checkout, review.
- **Notifications API** — flat list for Flutter parsing.

### VWA (Flutter)

- Register → verify email OTP → add vehicle (resend OTP supported).
- Forgot password → email OTP → verify → reset password.
- Profile edit: `PATCH auth/profile`, image picker, prefilled fields, email read-only, 10-digit phone validation.
- Notifications: pagination fix, list refresh on push (`NotificationRefreshNotifier`).
- Production env: `assets/env/.env.production` → `https://bikewash.kauwatech.com/api/v1/`.

### Edit Profile UX fixes

- `ProfileSettingScreen` loads profile on open; prefills name/email/phone.
- Email field disabled (not sent on save).
- Phone: digits only, exactly 10, validated on save.
- Avatar preview from network or newly picked file.

---

## Local Test URLs

| Service | URL |
|---------|-----|
| API | `http://localhost:8000/api/v1/` |
| Admin | `http://localhost:8000/admin` |
| Mailhog | `http://localhost:8025` |
| Seeded user | `user@user.com` / `secret` |

Physical device: `--dart-define=API_BASE_URL=http://<LAN_IP>:8000/api/v1/`

## Production URLs (configured)

| Service | URL |
|---------|-----|
| API | `https://bikewash.kauwatech.com/api/v1/` |
| Admin | `https://bikewash.kauwatech.com/admin` |

Deploy guide: `bike-wash/docs/deploy-backend.md`

---

## Firebase Manual Setup (required for real push)

1. Firebase Console → project **`vehicle-washing-application`** → Service accounts → Generate private key.
2. Save as `/home/kalind7/workspace/bike-wash/storage/app/firebase/service-account.json` (same path on VPS).
3. Backend `.env`: `FIREBASE_ENABLED=true`, `FIREBASE_PROJECT_ID=vehicle-washing-application`.
4. Flutter already has `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, `ENABLE_FIREBASE_NOTIFICATIONS=true`.

---

## Important Files (Recent)

- `lib/features/main/presentation/screens/profile_settings_screens.dart` — Edit Profile UI.
- `lib/features/profile/data/datasources/profile_remote_data_source.dart` — PATCH profile.
- `lib/features/auth/presentation/screens/` — OTP verify/forgot/reset screens.
- `lib/core/services/notification_service.dart` — FCM + foreground display.
- `lib/core/network/api_paths.dart` — `auth/profile`, `auth/update-fcm-token`.
- `bike-wash/app/Http/Controllers/Api/AuthController.php` — profile + OTP.
- `bike-wash/config/firebase.php` — server FCM config.
- `bike-wash/docs/endpoints.txt` — API reference.

## Verification Status

- `flutter test` — ~59 passing.
- Local Docker stack: `make up` in bike-wash.
- Production deploy pending user VPS rollout.

## Next Steps

- Deploy backend to `bikewash.kauwatech.com`.
- Add Firebase service account + production SMTP on VPS.
- Device E2E: OTP → profile photo → book → admin status → push.
- Wire Khalti/eSewa WebView and favorites API if needed before release.
