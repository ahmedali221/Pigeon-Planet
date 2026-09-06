# FCM (Firebase Cloud Messaging) Setup

Goal: receive push notifications even when the app is fully closed (killed),
not just backgrounded. The app's existing WebSocket
(`NotificationSocketService`) only works while the process is alive — FCM is
what wakes/notifies the device when it isn't.

This file covers two things:
1. What's already wired up in this repo, and the Firebase Console steps
   **you** need to do to make it functional (nobody but you can create your
   Firebase project or generate its config files).
2. The backend contract the app now expects — **not implemented yet**. It
   lives in the separate PPW (Django) repo.

---

## 1. What's already done in this repo

- **Dependencies** (`pubspec.yaml`): `firebase_core`, `firebase_messaging`.
- **Android** (`android/settings.gradle.kts`, `android/app/build.gradle.kts`):
  the `com.google.gms.google-services` Gradle plugin is wired in. It reads
  `android/app/google-services.json` at build time — **the build will fail
  until that file exists** (see step 3 below).
- **Android manifest** (`android/app/src/main/AndroidManifest.xml`): default
  notification channel/icon/color meta-data, so a push that arrives while
  the app is backgrounded or killed is drawn by the OS using the same
  channel as in-app notifications (`pigeon_planet_notifications`).
- **iOS** (`ios/Runner/AppDelegate.swift`, `ios/Runner/Info.plist`):
  `FirebaseApp.configure()` on launch, `UIBackgroundModes: remote-notification`
  so the app can wake for a push.
- **`lib/core/services/push_notification_service.dart`**: requests
  notification permission, fetches the FCM token and keeps it registered
  with the backend while signed in (via the new repository methods below),
  shows a local notification for pushes that arrive in the foreground
  (FCM never auto-displays those), and routes a notification tap to the
  notifications page — whether the app was merely backgrounded or cold-
  started from being fully killed.
- **`lib/main.dart`**: calls `Firebase.initializeApp()` and registers the
  background message handler before `runApp`.
- **`NotificationsRepository`/`NotificationsRemoteDataSource`**: new
  `registerDeviceToken` / `unregisterDeviceToken` methods, calling:
  - `POST /notifications/devices/register/` — body `{"token": "...", "platform": "android" | "ios"}`
  - `POST /notifications/devices/unregister/` — body `{"token": "..."}`

  These two endpoints **do not exist on the backend yet** — see section 2.

None of this can send you a real push yet: it needs your actual Firebase
project's config files, and a backend that calls Firebase to send the
message.

---

## 2. Firebase Console steps (you must do these)

### a) Create the project
1. Go to the [Firebase Console](https://console.firebase.google.com/) →
   **Add project** → name it (e.g. "Pigeon Planet") → finish the wizard
   (Google Analytics is optional, not needed for FCM).

### b) Register the Android app
1. In the project, **Add app → Android**.
2. **Package name must exactly match** the app's current `applicationId`:
   `com.example.pigeon_planet` (see `android/app/build.gradle.kts`).
   > This is still the Flutter template's placeholder ID. If you rename it
   > before publishing, you'll need to re-register the Android app in
   > Firebase with the new name and re-download the config file.
3. Download **`google-services.json`**.
4. Place it at **`android/app/google-services.json`** in this repo (same
   folder as `android/app/build.gradle.kts`). Do not commit it to a public
   repo if this ever goes public — it's safe in a private repo, but treat
   it like the rest of your backend config.

### c) Register the iOS app
1. **Add app → iOS**.
2. **Bundle ID must exactly match**: `com.example.pigeonPlanet` (see
   `PRODUCT_BUNDLE_IDENTIFIER` in `ios/Runner.xcodeproj/project.pbxproj`).
3. Download **`GoogleService-Info.plist`**.
4. Open `ios/Runner.xcworkspace` in Xcode, right-click the **Runner**
   group → **Add Files to "Runner"** → select the downloaded
   `GoogleService-Info.plist`. Make sure **Target Membership → Runner** is
   checked. (Dragging it in Finder without going through Xcode won't add it
   to the build — it must go through Xcode so it's registered in the
   project file.)

### d) Enable APNs for iOS (required — Android needs no equivalent step)
1. In an [Apple Developer](https://developer.apple.com/account) account,
   create an **APNs Authentication Key** (Certificates, Identifiers &
   Profiles → Keys → "+"), enable **Apple Push Notifications service**, and
   download the `.p8` file (you only get to download it once).
2. In Firebase Console → Project Settings → **Cloud Messaging** → **Apple
   app configuration** → upload that `.p8` key with its Key ID and your
   Apple Team ID.
3. In Xcode, select the **Runner** target → **Signing & Capabilities** →
   **+ Capability** → add **Push Notifications**, then add **Background
   Modes** and check **Remote notifications** (this should already be
   reflected in `Info.plist` from this repo's change, but the capability
   must also be added in Xcode so it's signed into the entitlements/
   provisioning profile).

### e) Verify
1. Run `flutter pub get` (needed after the `pubspec.yaml` change).
2. `flutter run` on a real device (FCM on iOS does **not** work on the
   Simulator — use a physical device or, for basic testing, Android).
3. Confirm the app doesn't crash on startup — that means
   `Firebase.initializeApp()` found valid config files.
4. Temporarily add a debug print of the token in
   `PushNotificationService._onToken` (or check backend logs once step
   3 below exists), copy the token, and in Firebase Console → **Engage →
   Messaging → New campaign → Notification** → send a test message to
   that token. You should see it appear:
   - App in foreground → shown via `awesome_notifications`.
   - App backgrounded/killed → shown by the OS automatically.
   - Tapping it → opens the app on the notifications page.

---

## 3. Backend work still required (PPW repo — not implemented here)

This session's scope was the Flutter app only. For a push to actually be
*sent* when the app is closed, the PPW (Django) backend needs:

### a) Store device tokens
A model, e.g. `DeviceToken(user, profile, token, platform, created_at,
updated_at)` with `token` unique. One user can have multiple tokens (one
per device they've logged in on).

### b) Two endpoints, matching what the Flutter app already calls
- `POST /api/notifications/devices/register/`
  Body: `{"token": "<fcm-token>", "platform": "android" | "ios"}`
  Auth required. Upserts the token for the current user/profile (if the
  token already exists under a different user, reassign it — that happens
  when a second account logs in on the same device).
- `POST /api/notifications/devices/unregister/`
  Body: `{"token": "<fcm-token>"}`
  Auth required. Deletes the token row. Called by the app on logout.

### c) A service that actually sends the push
Install `firebase-admin` (Python) and initialize it once from a **service
account JSON key** (Firebase Console → Project Settings → Service Accounts
→ Generate new private key). Store that file/its path via an env var
(e.g. `FCM_SERVICE_ACCOUNT_PATH`), never commit it.

For each of a user's registered tokens, send via
`firebase_admin.messaging.send_each()` (or `send_multicast` depending on
SDK version) with **both** a `notification` and a `data` payload:

```python
messaging.Message(
    token=token,
    notification=messaging.Notification(title=title, body=body),
    data={
        "notification_id": str(notification.id),
        "notification_type": notification.notification_type,
        "object_type": notification.object_type or "",
        "object_id": str(notification.object_id or ""),
        "target_url": notification.target_url or "",
    },
    android=messaging.AndroidConfig(
        notification=messaging.AndroidNotification(
            channel_id="pigeon_planet_notifications",
        ),
    ),
)
```

Sending both `notification` and `data` (rather than data-only) matters:
it's what lets the OS auto-draw the notification when the app is
backgrounded or killed, with zero Dart code needing to run. The Flutter
side already reads the same `notification`/`data` shape for foreground
display and tap routing.

On send failure with `UNREGISTERED` / `INVALID_ARGUMENT` (Firebase's way of
saying "this token is dead"), delete that `DeviceToken` row so it stops
being tried.

### d) Wire it into wherever notifications are already created
The backend already creates `Notification` rows and pushes them over the
WebSocket (`NotificationConsumer`, per `AGENTS.md`) — call the new FCM send
function from that same code path (e.g. a `post_save` signal on the
`Notification` model, or right after the WebSocket group-send call) so
every notification type in `NotificationType` (see
`lib/features/notifications/model/notification_model.dart`) also fires a
push, not just a subset.

### e) Settings
Add to Django settings:
```python
FCM_SERVICE_ACCOUNT_PATH = env("FCM_SERVICE_ACCOUNT_PATH", default=None)
```
and initialize `firebase_admin` lazily/once (e.g. in `apps.py`'s `ready()`)
guarded by `if FCM_SERVICE_ACCOUNT_PATH` so local dev without Firebase
credentials doesn't crash.

---

## Recap of files changed in this repo

- `pubspec.yaml`
- `android/settings.gradle.kts`, `android/app/build.gradle.kts`
- `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/values/colors.xml`
- `ios/Runner/AppDelegate.swift`, `ios/Runner/Info.plist`
- `lib/main.dart`
- `lib/core/di/injection.dart`
- `lib/core/services/push_notification_service.dart` (new)
- `lib/core/constants/api_constants.dart`
- `lib/features/notifications/model/datasources/notifications_remote_datasource.dart`
- `lib/features/notifications/model/notifications_repository.dart`
- `lib/features/notifications/model/notifications_repository_impl.dart`

Files you must add yourself (not committed — they're your project's real
secrets):
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
