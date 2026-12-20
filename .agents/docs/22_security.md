# 22 — Security

> Secrets, tokens, transport, storage, logging, and platform hardening for
> SaudiGuide. Security is enforced structurally (envied, secure storage,
> interceptor) and by review.

---

## Introduction

Security spans configuration secrets, authentication tokens, transport, at-rest
storage, logging hygiene, and platform permissions. SaudiGuide already isolates
secrets in obfuscated envied fields, stores tokens only in the OS keystore via
`flutter_secure_storage`, and injects credentials centrally in the API interceptor.
This document defines the rules and the roadmap items.

---

## Theory

Minimize the blast radius: secrets live in one place, tokens never touch general
storage or logs, transport is always TLS, and the UI only ever sees sanitized
messages. Each layer should be unable to leak what it doesn't hold.

---

## Architecture — security surfaces

```
Secrets      → core/env (envied, obfuscated) → AppConfig(apiKey, baseUrl)
Tokens       → SecureStorageService (flutter_secure_storage), base64-wrapped
Auth headers → APIInterceptor (X-Api-Key, Bearer) — callers never set them
Transport    → HTTPS base URLs; add pinning (roadmap)
At-rest data → Hive for non-sensitive cache; secure storage for secrets
Logging      → Log (debug/non-prod only); PrettyDioLogger debug-only
Permissions  → permission_handler via core/services/permission_service
```

---

## Secrets management (real)

Secrets are declared as obfuscated envied fields per environment and surfaced via
`AppConfig`:

```dart
@Envied(path: 'env/.env.dev', name: 'EnvDev')
abstract class EnvDev {
  @EnviedField(varName: 'BASE_URL', obfuscate: true) static final String baseUrl = _EnvDev.baseUrl;
  @EnviedField(varName: 'API_KEY',  obfuscate: true) static final String apiKey  = _EnvDev.apiKey;
}
```

Rules:
- **Never** hardcode secrets in Dart source or commit real values.
- `env/.env.*` files hold real secrets and must be git-ignored / injected in CI.
- `obfuscate: true` keeps values out of the readable binary (defense-in-depth, not
  a substitute for backend authorization).
- Generated `env.g.dart` is a build artifact; treat it as generated.

> Audit: ensure `env/.env.dev`, `.env.stage`, `.env.prod` are in `.gitignore` and
> provided via CI secrets. The committed sample values (`dev_api_key_12345`) must
> be placeholders only.

---

## Token handling (real)

Tokens live only in secure storage, base64-wrapped, under a fixed key:

```dart
@LazySingleton(as: SecureStorageService)
class SecureStorageServiceImpl extends SecureStorageService {
  static const String _tokenKey = 'auth_user_token';
  Future<void> saveToken(String token) => write(key: _tokenKey, value: base64UrlEncode(utf8.encode(token)));
  Future<String?> getToken() async {
    final enc = await read(key: _tokenKey);
    return enc == null ? null : utf8.decode(base64Url.decode(enc));
  }
}
```

Rules:
- Tokens never go into Hive, logs, analytics, crash reports, or navigation params.
- Logout clears the token (`deleteToken`) and cached user.
- The interceptor reads the token and sets `Authorization: Bearer` — features never
  handle it.

---

## Transport security

- All base URLs are HTTPS (from `AppConfig.baseUrl`).
- API key + bearer added centrally by `APIInterceptor`.
- **Roadmap:** add certificate pinning (Dio `badCertificateCallback` /
  platform pinning) for production; reject cleartext traffic
  (`android:usesCleartextTraffic="false"`, iOS ATS enabled).

---

## At-rest storage

| Data | Store | Encrypted |
|------|-------|-----------|
| Auth token | `flutter_secure_storage` | Yes (OS keystore/keychain) |
| Cached user profile | Hive | No — keep non-sensitive fields only |
| Feature cache | Hive | No |
| Preferences | Hive/secure as appropriate | depends |

Do not cache PII or secrets in Hive. If sensitive caching is required, use secure
storage or an encrypted Hive box (roadmap).

---

## Logging hygiene

- Use `Log`; it is gated to debug/non-prod (`shouldDebug`), so nothing logs in
  production.
- `PrettyDioLogger` is added only when `!kReleaseMode`.
- Never log tokens, passwords, full auth responses, or PII.
- Error messages shown to users are localized `Failure` messages, not stack traces.

---

## Platform & permissions

- Request permissions through `permission_service` (permission_handler); request
  the minimum, at the moment of need, with rationale.
- Geolocation/maps access is isolated in `location_services`; obtain consent.
- Keep platform capabilities (camera, notifications) least-privilege.

---

## Dependency Graph (secret/token flow)

```
env/.env.* ─► envied(obfuscated) ─► AppConfig(apiKey, baseUrl)
                                        │
SecureStorage(token) ──► APIInterceptor ┴─► Dio ─► HTTPS API
                                (adds X-Api-Key + Bearer + baseUrl)
```

## ASCII Diagram — what may hold secrets

```
[env files]  secret✔     [AppConfig] apiKey/baseUrl✔     [SecureStorage] token✔
[interceptor] reads token/key✔ (transient)
────────────────────────────────────────────────────────────────────
[Hive] token✘ PII✘        [Logs] token✘ PII✘      [State/UI] token✘  raw error✘
```

## Real-world Example

On login, the repository saves the token via `SecureStorageService.saveToken`
(base64) and caches only the non-sensitive `UserModel` in Hive. Every subsequent
request has `Authorization` injected by the interceptor — no feature code ever
reads or forwards the raw token.

## Best Practices

- One source of secrets (`envied`/`AppConfig`); one store for tokens (secure).
- Central credential injection (interceptor).
- Sanitized, localized user-facing errors.
- Least-privilege permissions, requested in context.
- Keep `.env.*` out of version control.

## Anti-patterns

- Hardcoded API keys/URLs in Dart.
- Tokens in Hive/logs/analytics/route params.
- Logging full requests/responses in release.
- Requesting all permissions upfront.

## Do / Don't

| Do | Don't |
|----|-------|
| `EnviedField(obfuscate: true)` | `const apiKey = '...'` |
| Secure storage for tokens | Hive for tokens |
| Interceptor sets `Authorization` | Manual header in features |
| Log sanitized failures | Log tokens/PII |

## Bad Example

```dart
// ❌ hardcoded secret + token in prefs + logging a token
const apiKey = 'sk_live_123';
prefs.setString('token', token);
print('token=$token');
```

## Refactoring Example

Move the key to an `EnviedField`, store the token via `SecureStorageService`, and
remove all token logging; let the interceptor attach credentials.

## Interview Notes

- Defense-in-depth: obfuscation + secure storage + central injection + TLS.
- Structural confinement means most layers *cannot* leak secrets.

## Performance Notes

Security controls (secure storage reads, TLS) are negligible vs. network latency;
do not disable them for speed.

## Security Notes (roadmap)

- Certificate pinning for production.
- Encrypted Hive box for any sensitive cache.
- Firebase Crashlytics with PII scrubbing when added ([23_firebase.md](23_firebase.md)).
- Jailbreak/root detection if threat model requires.
- Enforce cleartext-traffic disabled on both platforms.

## Testing Notes

- Assert tokens are written via `SecureStorageService` (mocked), not Hive.
- Assert logout clears token + user.
- Add a test/lint ensuring no secret literals in source.

## PR Checklist

- [ ] No secrets in source; `.env.*` git-ignored.
- [ ] Tokens only via secure storage.
- [ ] No token/PII logging; no release-mode request logging.
- [ ] Permissions least-privilege, in-context.

## Architecture Checklist

- [ ] Secrets confined to `core/env`/`AppConfig`.
- [ ] Credentials injected by interceptor.
- [ ] Sensitive data not cached in Hive.

## References

- [13_networking.md](13_networking.md) · [23_firebase.md](23_firebase.md) · [24_flavors.md](24_flavors.md) · [12_dependency_injection.md](12_dependency_injection.md)

## Decision Notes

- **DN-22** Tokens are base64-wrapped inside secure storage (encoding, not
  encryption — the OS keystore provides encryption). Certificate pinning and
  encrypted Hive boxes are tracked roadmap items, not yet implemented.

## Summary

Secrets live only in obfuscated envied fields exposed via `AppConfig`; tokens live
only in `flutter_secure_storage`; the `APIInterceptor` injects credentials centrally
over HTTPS. Hive never holds tokens or PII, logging is debug/non-prod only, and
permissions are least-privilege. Certificate pinning and encrypted caches are the
next hardening steps.
