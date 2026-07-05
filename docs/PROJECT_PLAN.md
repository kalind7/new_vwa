# Vehicle Washing App Project Plan

## Delivery Rules

- Target platforms are Android and iOS only.
- State management will use Provider.
- The app will use live APIs from Postman as the source of truth.
- Firebase is configured for Android and iOS and will be used for push notifications.
- I will not build APKs or create release builds unless you explicitly request it.
- The user explicitly allowed `flutter run -d OJUSLVIVT4BE75JZ` after Milestone 3 for runtime/UI smoke testing.
- After each feature integration, I will run static verification such as `flutter analyze` and focused tests.
- Do not commit unless the user explicitly asks.

## Foundation

1. Configure dependencies for API, Provider state, local preferences, local cache, maps, Firebase notifications, and tests.
2. Keep environment values in `assets/env/.env` during development (`USE_MOCK_DATA` toggle), then move real secrets to secure CI or platform config before release.
3. Use a feature-first structure under `lib/features`.
4. Use shared infrastructure under `lib/core`, `lib/config`, and `lib/shared`.

## Feature Order

1. Authentication
   - Email/password login. **Done.**
   - Sign up. **Done.**
   - Token storage with `LocalStorageService` (`shared_preferences`). **Done.**
   - Remember Me, onboarding-once flag, splash resolver, logout (token-only). **Done.**
   - Dio authorization interceptor. **In use.**
   - OTP send/verify for register email verification. **Done (local Mailhog).**
   - Forgot-password OTP + reset. **Done (local Mailhog).**
   - Future: phone OTP login (SMS env prepared; UI still email login).

2. Home, Stations, and Search
   - Station list API (All / Nearby / Less distance tabs). **Done.**
   - `POST locations` before suggest-nearest. **Done.**
   - Search/filter UI (filter icon present; map search re-enabled in Dev Handoff). **Partial.**
   - Station detail API. **Done.**
   - Loading, empty, and error states per tab. **Done for list.**

3. Google Maps
   - Location permission handling (in-Home geolocation for label and nearest APIs). **Partial.**
   - Show washing stations as map markers. **Partial (flutter_map on home/search).**
   - Navigate to selected station using external maps. **Static UI only.**

4. Booking
   - Service selection. **Done (API products).**
   - Date/time slot selection. **Partial (client-generated slots).**
   - Create booking. **Done.**
   - Booking history. **Done (My Wash tab).**

5. Payments
   - Khalti integration. **Partial (initiate API; WebView pending).**
   - eSewa integration. **Partial (initiate API; WebView pending).**
   - Backend payment verification before marking booking as paid. **COD done.**
   - Billing UI complete.

6. Notifications
   - Firebase Cloud Messaging setup. **Done (needs service account JSON on server).**
   - Foreground local notification display. **Done.**
   - Device token registration API. **Done (`POST auth/update-fcm-token`).**
   - In-app notification list. **Done (refreshes on push).**
   - Push on: register, first vehicle, promo, booking, status change, checkout, review. **Done (backend).**

7. Profile
   - GET `auth/me`. **Done.**
   - PATCH `auth/profile` (name, phone, profile picture). **Done.**
   - Edit Profile UI: prefilled, email read-only, 10-digit phone validation. **Done.**

8. Polish and Release Readiness
   - Figma UI matching. **Mostly done (Dev Handoff complete).**
   - Error handling and validations (`AppToast`, soft HTTP on stations). **Done.**
   - Unit and widget tests — **~59 passing**.
   - Android/iOS configuration review. **Pending production deploy.**
   - Deploy to `https://bikewash.kauwatech.com`. **Pending.**

## Verification After Each Feature

- `flutter analyze` when code changes.
- Focused unit/widget tests for the touched feature (one feature at a time).
- Manual run from the user side on device `OJUSLVIVT4BE75JZ`.

## Current Setup Status

- Flutter app created as `vwa`.
- Android package path is `com.kauwatech.vwa`.
- Provider foundation added.
- Firebase notification dependencies, native config files, and service skeleton added.
- Milestones 1–5 static UI + Dev Handoff UI completed.
- **Current branch: `editprofile-notification`.**
- **Backend:** `/home/kalind7/workspace/bike-wash` (Docker local; production target `bikewash.kauwatech.com`).
- Customer API golden path wired locally with `USE_MOCK_DATA=false`.
- Remaining: production deploy, Firebase service account on VPS, real SMTP, wallet WebView, favorites/rewards UI.
- User runs live device tests; assistant does not commit unless asked.
