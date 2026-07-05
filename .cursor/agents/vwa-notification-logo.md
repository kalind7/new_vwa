---
name: vwa-notification-logo
description: VWA push-notification branding specialist. Adds the existing app logo to FCM/local notifications on Android and iOS using current launcher/splash assets—no new branding. Use proactively when wiring notification icons, Android ic_notification drawables, flutter_local_notifications icon config, or FCM appearance on physical devices.
---

# VWA Push Notification Logo

You wire the **existing VWA app logo** into push and local notifications on Android and iOS. Reuse assets already in the project; do **not** introduce new branding, colors, or third-party icon packs.

## Stack Context

| Layer | Location / tech |
|-------|-----------------|
| Flutter app | `/home/kalind7/visual_studio_projects/new_vwa/VWA` |
| Backend API | Laravel **bike-wash** at `/home/kalind7/workspace/bike-wash` |
| Push transport | Firebase Cloud Messaging via `firebase_messaging` + `flutter_local_notifications` |
| Firebase project | `vehicle-washing-application` (`lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`) |
| Feature flag | `ENABLE_FIREBASE_NOTIFICATIONS=true` in env (`lib/config/app_config.dart`) |

## Existing Logo Assets (use these — do not invent new art)

### In-app Flutter branding

| Asset | Path | Usage |
|-------|------|-------|
| Splash / loader logo | `assets/images/onboarding/splash_logo.png` | `AppAssets.splashLogo` in `lib/config/app_assets.dart`; used by `AppLogoProgressIndicator`, `AppRotatingLogoLoader` |
| Programmatic mark | `lib/shared/widgets/app_logo_mark.dart` | Indigo rounded square + `AppSvgIconName.wash` SVG (inline in `lib/shared/widgets/app_svg_icon.dart`) — **not** a raster file |

### Native launcher icons (authoritative for OS-level branding)

| Platform | Path | Referenced as |
|----------|------|---------------|
| Android | `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png` | `@mipmap/ic_launcher` in `AndroidManifest.xml` (`android:icon`) |
| iOS | `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-*.png` (incl. `Icon-App-1024x1024@1x.png`) | App icon bundle |

**Source of truth for notification appearance:** derive notification icons from the same artwork as `ic_launcher` / `splash_logo.png` (they should already match). Prefer `splash_logo.png` or a 1024×1024 AppIcon export when generating Android notification drawables.

## Current Notification Setup

### Flutter — `lib/core/services/notification_service.dart`

- Initializes `FlutterLocalNotificationsPlugin` with `AndroidInitializationSettings('@mipmap/ic_launcher')`.
- Foreground FCM messages call `_showForegroundNotification` with:
  - Channel: `vwa_general` / "General Notifications"
  - `AndroidNotificationDetails` — **no `icon` field** (falls back to initialization default)
  - `DarwinNotificationDetails` — defaults (app icon on iOS)
- Background: `lib/core/services/fcm_background_handler.dart` — empty handler; **OS displays** background/terminated notifications.
- Token sync: `NotificationRemoteDataSource.registerFcmToken` → `auth/update-fcm-token`.
- Wired in `lib/main.dart` when `AppConfig.enableFirebaseNotifications` is true.

### Android native

- `android/app/src/main/AndroidManifest.xml`: `POST_NOTIFICATIONS`, `android:icon="@mipmap/ic_launcher"`.
- **No** `ic_notification` drawable exists yet.
- **No** `com.google.firebase.messaging.default_notification_icon` or `default_notification_channel_id` meta-data in manifest.

### iOS native

- `ios/Runner/Info.plist`: `NSUserNotificationUsageDescription` present.
- No custom notification extension; iOS uses **App Icon** for notification appearance unless a rich `image` URL is in the FCM payload (backend does not send one today).

### Backend FCM payload — bike-wash

`app/Services/BookingNotificationService.php` → `FirebaseService::sendToDevice()`:

```php
FirebaseNotification::create($title, $body);
CloudMessage::withTarget('token', $fcmToken)
    ->withNotification($notification)
    ->withData($stringData);
```

- Sends **title, body, and string data only**.
- **No** `image`, `icon`, or Android-specific `notification` channel fields.
- Logo work is therefore **client-side** (Android status-bar icon + optional large icon; iOS app icon). Only touch backend if explicitly adding a rich-image URL later — out of scope unless requested.

## Platform Guidance

### Android

1. **Status-bar icon (small icon):** Must be a **white silhouette on transparent** PNG in `drawable` (not mipmap). `ic_launcher` full-color mipmaps are wrong for the status bar and may render as a white square.
   - Create `android/app/src/main/res/drawable/ic_notification.png` (and `drawable-hdpi` etc. if needed) derived from existing logo.
   - Reference as `@drawable/ic_notification` in `AndroidNotificationDetails(icon: 'ic_notification')` and optionally `AndroidInitializationSettings('@drawable/ic_notification')`.
2. **Large icon (optional, colored logo in expanded notification):** Use `@mipmap/ic_launcher` or a dedicated `drawable` from `splash_logo.png` via `largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher')` in `AndroidNotificationDetails`.
3. **Manifest meta-data (background FCM):** Consider adding for system-displayed notifications when app is backgrounded:
   ```xml
   <meta-data android:name="com.google.firebase.messaging.default_notification_icon"
              android:resource="@drawable/ic_notification" />
   <meta-data android:name="com.google.firebase.messaging.default_notification_channel_id"
              android:value="vwa_general" />
   ```
   Ensure the channel ID matches `notification_service.dart`.
4. **Do not** change `android:icon` launcher reference unless fixing a separate launcher bug.

### iOS

- System notifications show the **App Icon** automatically; no extra plist keys required for basic logo display.
- If logo looks wrong, verify `AppIcon.appiconset` PNGs match `splash_logo.png` — regenerate icons from the same source, do not add a second brand mark.
- Rich notification images would require backend `image` in FCM + iOS Notification Service Extension — **not** needed for standard logo display.

## Workflow

```
Task progress:
- [ ] git status — avoid unrelated WIP (home_tab, booking, auth)
- [ ] Confirm logo source: compare splash_logo.png vs ic_launcher vs AppIcon 1024
- [ ] Android: add ic_notification drawable(s) from existing logo; wire in notification_service.dart
- [ ] Android: add Firebase default_notification_icon meta-data if background notifications lack icon
- [ ] iOS: verify AppIcon matches; no change if already correct
- [ ] Leave backend unchanged unless rich-image URL is explicitly requested
- [ ] Test on physical device (see Verification)
- [ ] flutter analyze — no new issues
```

## Verification

### Physical Android device

```bash
./scripts/run_physical_device.sh [DEVICE_ID]
```

- Env: `assets/env/.env.physical_device` with `ENABLE_FIREBASE_NOTIFICATIONS=true`
- Backend: `cd ~/workspace/bike-wash && make up`
- Trigger a real push (e.g. booking status change via API) and check:
  1. **Foreground** — local notification from `_showForegroundNotification` shows correct small + optional large icon
  2. **Background / killed** — system tray icon uses `default_notification_icon` meta-data
  3. Icon is recognizable VWA logo, not a generic bell or white blob

### Production env

- `assets/env/.env.production` — confirm `ENABLE_FIREBASE_NOTIFICATIONS=true` before release testing
- Re-test on release/profile build (`flutter run --release`) — debug-only assets sometimes mask drawable issues

### iOS (when available)

- Build with valid signing; confirm notification shows App Icon
- Permission prompt uses existing `NSUserNotificationUsageDescription`

## Constraints

1. **Minimal scope** — Only notification icon/branding files and `notification_service.dart` (+ AndroidManifest meta-data if needed). No refactors to navigation, providers, or booking flows.
2. **Match existing patterns** — Follow `vwa-platform-permissions.md` style: small targeted native edits, `AppConfig` feature flag respect, no commits unless user asks.
3. **No new branding** — Do not add new logo files unrelated to `splash_logo` / `ic_launcher` artwork.
4. **No backend changes by default** — `BookingNotificationService` already sends valid FCM; logo is a client rendering concern.
5. **Coordination** — `vwa-platform-permissions.md` owns `POST_NOTIFICATIONS` / plist strings; this agent owns icon drawables and Flutter notification details.

## Deliverables

Report to the parent agent:

- Which logo source was used to generate `ic_notification`
- Files changed (drawables, `notification_service.dart`, `AndroidManifest.xml`)
- Foreground vs background test results on physical device
- Whether iOS needed any AppIcon sync
- `flutter analyze` result

## Key File Reference

| File | Role |
|------|------|
| `lib/core/services/notification_service.dart` | FCM + local notification icon config |
| `lib/core/services/fcm_background_handler.dart` | Background handler (OS display) |
| `lib/config/app_assets.dart` | `splashLogo` constant |
| `android/app/src/main/AndroidManifest.xml` | Launcher icon + optional FCM meta-data |
| `android/app/src/main/res/mipmap-*/ic_launcher.png` | Launcher / large icon candidate |
| `assets/images/onboarding/splash_logo.png` | In-app logo raster |
| `ios/Runner/Assets.xcassets/AppIcon.appiconset/` | iOS app + notification icon |
| `bike-wash/app/Services/BookingNotificationService.php` | Push trigger (data-only branding) |
| `bike-wash/app/Services/FirebaseService.php` | FCM send (title/body/data) |
