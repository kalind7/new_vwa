# Golden-path E2E validation (local)

## Prerequisites

1. Backend: `cd /home/kalind7/workspace/bike-wash && make up`
2. Flutter `.env`: `API_BASE_URL=http://localhost:8000/api/v1/` (or LAN IP for physical device)
3. Optional: `bash docs/api_smoke.sh` in bike-wash
4. Firebase push: place `storage/app/firebase/service-account.json` + `FIREBASE_ENABLED=true` (optional for OTP/booking tests)

## Auth + OTP flow (new user)

1. Sign up with new email + password + 10-digit phone
2. Verify email OTP (check Mailhog: http://localhost:8025)
3. Add vehicle → main shell
4. Profile → Edit Profile: fields prefilled; email read-only; change name/phone/photo

## Auth + OTP flow (forgot password)

1. Forgot password → enter email
2. Get OTP from Mailhog → verify → reset password
3. Login with new password

## Mobile booking flow

1. Login as `user@user.com` / `secret` (or new registered user)
2. Home → pick station → Book a slot → service → checkout → COD
3. Admin: http://localhost:8000/admin/bookings → confirm booking status
4. My Wash → open booking → status updates (poll or pull-to-refresh)
5. Notifications bell → booking update appears
6. Complete booking in admin → leave review from payment success path

## Push notification flow (requires Firebase service account)

1. Log in on device (FCM token registers via `POST auth/update-fcm-token`)
2. Trigger events: register, add vehicle, book slot, admin status change, checkout, review
3. Verify push arrives and in-app notification list refreshes

## Admin flow

1. Dashboard shows today's KPIs and recent bookings
2. Bookings queue: filter by status, update to `confirmed` → `in_wash` → `completed`
3. Customer receives mobile notification on each status change (if FCM enabled)

## Production testing (after VPS deploy)

- API: `https://bikewash.kauwatech.com/api/v1/`
- Admin: `https://bikewash.kauwatech.com/admin`
- Flutter: `flutter run --dart-define=ENV_FILE=assets/env/.env.production`
