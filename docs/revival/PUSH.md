# Push notifications: the gap and the plan

pgpbase serves chat in realtime while the app is connected, but phones get nothing when the app
is backgrounded: the apps register a Firebase (Android) or APNs (iOS) token with
`device/push_token`, and only Keybase holds the credentials to deliver to those channels.

## How tokens flow in this client

- `shared/constants/push.tsx` picks the token type: `apple`, `appledev` (dev APNs via
  `isDevApplePushToken`), or `androidplay`.
- `shared/reducers/push.tsx` handles `PushGen.updatePushToken` and forwards it to the service,
  which posts it to `device/push_token`.
- Android delivery goes through
  `shared/android/app/src/main/java/io/keybase/ossifrage/KeybasePushNotificationListenerService.java`
  (extends `FirebaseMessagingService`); Firebase is initialized in
  `rnmodules/react-native-kb/android/src/main/java/com/reactnativekb/KbModuleImpl.java`.
  The Gradle wiring references `com.google.firebase:firebase-messaging`.

The `appledev` token type is precedent: a fork can add token types and have servers treat them
independently.

## Path A: fork-owned Firebase project (fastest)

1. Create a Firebase project for the fork and download `google-services.json` into
   `shared/android/app/`. The package id can stay `io.keybase.ossifrage`; FCM project membership
   is carried by `google-services.json`, not the application id.
2. Server side: pgpbase needs to store `device/push_token` values and deliver wake-ups via the
   FCM HTTP v1 API with a service account from that project. This is a small addition to the
   gregor/chat service and the natural first server-side PR.
3. iOS analog: an APNs key for the fork's team, delivered the same way.

Wake-up payloads must stay metadata-free: deliver only a sync nudge and let the client pull
through gregor, exactly as upstream does.

## Path B: UnifiedPush (no Google services)

1. Add a `unifiedpush` token type in `shared/constants/push.tsx` alongside `androidplay`.
2. Add a UnifiedPush connector receiver on Android that registers the distributor endpoint as
   the push token, and an unencrypted wake-up handler.
3. Server side: gregor/chat POSTs a bodyless wake-up to the stored endpoint when a conversation
   version advances. No metadata beyond "something happened to user X" reaches the endpoint
   operator, and users can self-host that endpoint.

Path B is the better long-term fit for self-hosted instances (no Google account, no vendor
lock-in); Path A is the shorter path for the existing Play-distributed app. They are not
exclusive: both ride the same `device/push_token` registration and differ only in token type
and delivery backend.
