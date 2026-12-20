# 23 — Firebase

> Firebase in SaudiGuide today: `firebase_core` bootstrap + `firebase_messaging`
> push. This document covers the current implementation and the migration path to
> Crashlytics, Analytics, and Remote Config.

---

## Introduction

Firebase provides backend platform services. In the current codebase, only
**Core** (initialization) and **Cloud Messaging** (push notifications) are wired,
behind `core/services/firebase`. Firebase must never be called from the
presentation layer — it is accessed through services and, for business flows, via
the repository/data-source boundary.

> **Scope note (DN-03):** the enterprise brief lists Firebase Auth, Crashlytics,
> Analytics, and Remote Config. These are **not yet** dependencies. Sections below
> mark current vs. roadmap explicitly. AI agents must not assume these packages
> exist; add them deliberately per the migration plan.

---

## Theory

Firebase SDKs are platform "drivers." Under Clean Architecture they belong at the
edge (services/data), wrapped behind app-owned abstractions so features depend on
intent (`sendPush`, `logEvent`) rather than the SDK. This keeps the domain pure and
makes Firebase swappable/mizable.

---

## Architecture (current)

```
core/services/firebase/
├── firebase_service.dart            # FirebaseService: idempotent init()
└── firebase_messaging_service.dart  # FCM token, permission, message streams

core/services/notification/
└── local_notification_service.dart  # display notifications (flutter_local_notifications)

core/services/parser/payload_parser.dart  # parse push payloads
```

Presentation consumes messaging through a Cubit (e.g. `notifications` feature),
never by calling FCM directly in a widget.

---

## FirebaseService (real)

Central, idempotent bootstrap so multiple callers can safely `init()`:

```dart
@lazySingleton
class FirebaseService {
  bool _initialized = false;
  bool get isInitialized => _initialized || Firebase.apps.isNotEmpty;

  Future<FirebaseApp> init() async {
    if (_initialized && Firebase.apps.isNotEmpty) return Firebase.app();
    final app = Firebase.apps.isEmpty ? await Firebase.initializeApp() : Firebase.app();
    _initialized = true;
    return app;
  }
}
```

Call `init()` during startup (after DI, before using any Firebase feature).
Consider deferring to just after first frame if it affects cold-start UX.

---

## Cloud Messaging (current)

`FirebaseMessagingService` owns FCM: permission request, token retrieval,
foreground/background message handling, and forwarding to
`local_notification_service` for display. Payloads are parsed by `payload_parser`
into typed data, then routed (e.g. deep link) through the router.

Rules:
- Request notification permission via `permission_service` at an appropriate moment.
- Background handlers must be top-level/static functions (platform requirement).
- Convert payloads to typed models before use; never trust raw maps in the UI.
- Route navigation from a notification through go_router, not ad hoc.

```
FCM message ─► FirebaseMessagingService ─► PayloadParser ─► typed payload
   ├─ foreground ─► LocalNotificationService.show(...)
   └─ tap        ─► AppRouter route (deep link)
```

---

## Migration path (roadmap)

Add each service deliberately; keep it behind a service abstraction.

### Crashlytics (roadmap)
- Add `firebase_crashlytics`.
- Route `FlutterError.onError` and `PlatformDispatcher.instance.onError` to
  Crashlytics.
- Forward `Log.error`/`Log.fatalError` to `recordError` (non-fatal) in
  prod/stage.
- **Scrub PII/tokens** before recording. Enable only in non-debug builds.

### Analytics (roadmap)
- Add `firebase_analytics`; wrap in an `AnalyticsService` with typed events
  (`logEvent(name, params)`).
- Call from Cubits (intent-level) or a navigation observer, never from widgets
  with hardcoded strings.
- Respect consent; no PII in event params.

### Remote Config (roadmap)
- Add `firebase_remote_config`; wrap in a `RemoteConfigService` exposing typed
  flags with safe defaults.
- Fetch/activate at startup; expose flags through DI so features read typed values.
- Combine with flavors for environment-specific defaults.

### Firebase Auth (roadmap, if adopted)
- Would live behind `AuthRemoteDataSource` as an alternate/additional data source;
  the `AuthRepository` contract stays unchanged. Presentation is unaffected.

---

## Dependency Graph

```
main() ─► configureDependencies() ─► FirebaseService.init()
FirebaseMessagingService ─► FirebaseService, PayloadParser, LocalNotificationService, PermissionService
notifications feature (Cubit) ─► messaging service (via use case/repository)
(roadmap) CrashlyticsService / AnalyticsService / RemoteConfigService behind DI
```

## ASCII Diagram — layering rule

```
presentation ──► (Cubit) ──► use case ──► repository ──► FirebaseDataSource/Service
     ✘ presentation ──► FirebaseMessaging.instance    (forbidden)
```

## Real-world Example

A promotional push arrives: `FirebaseMessagingService` receives it, `PayloadParser`
turns it into a typed payload, `LocalNotificationService` displays it, and tapping
routes via `AppRouter` to the relevant offer page — all without any widget touching
the FCM SDK.

## Best Practices

- Wrap every Firebase SDK behind an app service.
- Initialize once via `FirebaseService`.
- Parse payloads to typed models.
- Add Crashlytics/Analytics/Remote Config behind abstractions, prod-gated,
  PII-scrubbed.

## Anti-patterns

- `FirebaseMessaging.instance` or `FirebaseAuth.instance` in a widget/Cubit.
- Logging PII/tokens to Crashlytics/Analytics.
- Untyped payload maps in the UI.
- Initializing Firebase in multiple ad hoc places.

## Do / Don't

| Do | Don't |
|----|-------|
| `FirebaseService.init()` once | `Firebase.initializeApp()` scattered |
| Service abstraction per feature | SDK calls in presentation |
| Typed payloads | Raw `RemoteMessage.data` in UI |
| PII-scrubbed analytics | User emails/tokens in events |

## Bad Example

```dart
// ❌ SDK in a widget + untyped payload + PII event
FirebaseMessaging.onMessage.listen((m) => showDialog(...m.data['title']...));
FirebaseAnalytics.instance.logEvent(name: 'login', parameters: {'email': user.email});
```

## Refactoring Example

Move the listener into `FirebaseMessagingService`, parse via `PayloadParser`,
display through `LocalNotificationService`, and log an analytics event with no PII
via a wrapped `AnalyticsService`.

## Interview Notes

- Firebase = edge driver; wrap it, keep domain pure.
- Idempotent init avoids "already initialized" crashes.
- Background handlers must be top-level functions.

## Performance Notes

- Defer non-critical Firebase init until after first frame if it delays cold start.
- Remote Config: fetch async with cached defaults; don't block UI on network.

## Security Notes

- Scrub tokens/PII before Crashlytics/Analytics.
- Gate crash/analytics to non-debug builds.
- Store FCM tokens server-side via the secured API, not in logs.
- See [22_security.md](22_security.md).

## Testing Notes

- Mock the Firebase service abstractions; do not init real Firebase in unit tests.
- Test payload parsing with representative message fixtures.

## PR Checklist

- [ ] No Firebase SDK in presentation.
- [ ] Init via `FirebaseService`.
- [ ] Payloads typed; navigation via router.
- [ ] New Firebase deps wrapped, prod-gated, PII-scrubbed.

## Architecture Checklist

- [ ] Firebase behind services/data only.
- [ ] Repository contract unchanged by data-source choice.
- [ ] Roadmap services added behind DI abstractions.

## References

- [22_security.md](22_security.md) · [24_flavors.md](24_flavors.md) · [12_dependency_injection.md](12_dependency_injection.md) · [11_navigation.md](11_navigation.md)

## Decision Notes

- **DN-23** Current Firebase scope is Core + Messaging only. Crashlytics,
  Analytics, Remote Config, and Auth are roadmap and must be added intentionally,
  each behind an app-owned service abstraction, before any feature uses them.

## Summary

Firebase is confined to `core/services` behind app-owned abstractions.
`FirebaseService` performs idempotent init; `FirebaseMessagingService` handles push
with typed payloads and router-based navigation. Crashlytics, Analytics, and Remote
Config are roadmap items to be wrapped, prod-gated, and PII-scrubbed. Presentation
never touches a Firebase SDK.
