# 14 — Error Handling

> One error model across the app: `Failure` / `FailureType` (typed, localized) at
> the data edge; `FailureState` in presentation; raw exceptions never escape data.

---

## Introduction

SaudiGuide uses a **typed-exception** error strategy. Low-level errors
(`DioException`, cache errors, unexpected throwables) are mapped to a small set of
`Failure`/`FailureType` values at the data boundary via `Failure.handle`.
Repositories rethrow these; use cases propagate them; Cubits catch them and emit an
error state implementing `FailureState`; shared listeners render a localized dialog.

---

## Theory

A single, typed error vocabulary makes failures predictable and localizable. By
mapping infrastructure exceptions to domain-safe failures at one boundary, the rest
of the app handles a closed set of cases with localized messages, never leaking
stack traces or transport details into the UI.

---

## Architecture

```
core/infrastructure/data/errors/
├── failure.dart      # Failure (Equatable, Exception), FailureType enum, Failure.handle
└── exceptions.dart   # UnexpectedException, ServerException, CacheException (part of failure.dart)

core/infrastructure/presentation/states/failure_state.dart  # FailureState + buildErrorListener
```

Error flow:

```
Dio/raw error → Failure.handle(e) → Failure/FailureType (data)
   → repository rethrows → use case propagates
      → Cubit catch → emit(<Error> implements FailureState)
         → buildErrorListener → context.openFailureDialog(errorMessage)
```

---

## The Failure model (real)

```dart
class Failure extends Equatable implements Exception {
  final String message;
  const Failure([this.message = '']);
  @override String toString() => "Exception: ${message.tr()}"; // localized
  static Exception handle(dynamic error) {
    switch (error) {
      case Failure failure: return failure;
      case DioException dio: return _handleDioError(dio);
      default: return UnexpectedException(error.toString());
    }
  }
}
```

`FailureType` is an `enum implements Failure` carrying a localization key per case:

```dart
enum FailureType implements Equatable, Failure {
  unauthorized(LocalizationKeys.unauthorizedError),
  notFound(LocalizationKeys.notFoundError),
  connectTimeout(LocalizationKeys.timeoutError),
  noInternetConnection(LocalizationKeys.noInternetError),
  cacheError(LocalizationKeys.cacheError),
  errorOccurred(LocalizationKeys.unknownError),
  // … full set in failure.dart
  ;
  const FailureType(this.message);
  @override final String message;
}
```

Specialized exceptions extend `Failure`:

```dart
class ServerException extends Failure { const ServerException(super.message); }
class CacheException extends Failure { const CacheException(super.message); }
class UnexpectedException extends Failure { const UnexpectedException(super.message); }
```

---

## Mapping Dio errors (real)

```dart
static Exception _handleDioError(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout: return FailureType.connectTimeout;
    case DioExceptionType.sendTimeout:       return FailureType.sendTimeout;
    case DioExceptionType.receiveTimeout:    return FailureType.receiveTimeout;
    case DioExceptionType.connectionError:   return FailureType.noConnectionError;
    case DioExceptionType.cancel:            return FailureType.cancel;
    case DioExceptionType.badResponse:
      final msg = error.response?.data?["message"] ?? error.message ?? error.response?.statusMessage ?? LocalizationKeys.unknownError;
      return ServerException(msg);
    default: return FailureType.errorOccurred;
  }
}
```

---

## Where each layer handles errors

| Layer | Responsibility |
|-------|----------------|
| Data source | Throw `ServerException(response.errorMessage)` on non-success; base throws `FailureType.noInternetConnection` when offline. |
| Repository | Wrap **every** `catch` with `throw Failure.handle(e)`. |
| Use case | Propagate (do not swallow). |
| Cubit | `try/catch` → `emit(<Error>(e.toString()))` (error state implements `FailureState`). |
| Presentation | `buildErrorListener` renders `context.openFailureDialog(errorMessage)`. |

Repository example:

```dart
@override
Future<User> login(LoginCredentials c) async {
  try { /* … */ return _processAuthResponse(result); }
  catch (e) { throw Failure.handle(e); }
}
```

Cubit example:

```dart
try {
  emit(const AuthLoading());
  final result = await runLatest<User>(AuthOperation.login, _loginUseCase(creds));
  if (result.isCanceled) return;
  emit(AuthAuthenticated(result.requireValue<User>()));
} catch (e) {
  emit(AuthError(e.toString()));
}
```

Presentation:

```dart
final class CategoriesError extends CategoriesState implements FailureState {
  @override final String errorMessage;
  const CategoriesError({required this.errorMessage});
}
// page
buildErrorListener<CategoriesCubit, CategoriesState>();
```

---

## Dependency Graph

```
data source ─throws→ ServerException/FailureType
repository  ─Failure.handle(e)→ Failure
use case    ─propagates→
Cubit       ─catch→ emit(Error implements FailureState)
listener    ─render→ openFailureDialog(errorMessage.tr())
```

## ASCII Diagram — end to end

```
API 401 ──► Dio badResponse ──► ServerException(msg)
   └► repo catch ──► Failure.handle ──► ServerException
        └► use case ──► Cubit catch ──► emit(AuthError(msg))
             └► buildErrorListener ──► FailureDialog("msg".tr())
```

## Real-world Example

`logout()` demonstrates partial-failure handling: it records the server failure,
always clears the local session in `finally`, then rethrows — so the UI shows the
error while the device still ends up logged out.

## Best Practices

- Map at exactly one boundary: `Failure.handle` in repositories.
- Use `FailureType` for known conditions; `ServerException` for server messages.
- Localize via the `message` key (`.tr()`), never hardcode English.
- Error states implement `FailureState` for uniform rendering.

## Anti-patterns

- Letting `DioException` reach a Cubit or widget.
- Swallowing errors silently (`catch (_) {}`).
- Building bespoke error dialogs per screen.
- Showing raw `e.toString()` stack traces to users.

## Do / Don't

| Do | Don't |
|----|-------|
| `throw Failure.handle(e)` | `rethrow` raw Dio errors |
| `FailureType.notFound` | `throw 'not found'` |
| `implements FailureState` | Custom error plumbing |
| `.tr()` messages | Hardcoded strings |

## Bad Example

```dart
// ❌ raw exception surfaces to UI, unlocalized, screen-specific dialog
try { await Dio().post('/login'); }
catch (e) { showDialog(context: context, builder: (_) => AlertDialog(title: Text(e.toString()))); }
```

## Refactoring Example

Wrap the data call in a data source that throws `ServerException`, wrap the repo
`catch` with `Failure.handle`, emit an `AuthError` state, and render via
`buildErrorListener`. Delete the inline dialog.

## Interview Notes

- The strategy is typed exceptions + a presentation `FailureState`, not `Either`.
- `Failure.handle` is the single normalization point.
- `FailureType` doubles as an `Exception` and an `Equatable` value.

## Performance Notes

Mapping is O(1) switch logic; no reflection. Localization resolves lazily at render.

## Security Notes

Users see localized, safe messages only. Raw errors are logged via `Log.error`
(debug/non-prod), never shown or sent in release.

## Testing Notes

```dart
test('maps 404 to notFound', () {
  final f = Failure.handle(DioException(requestOptions: ro, response: Response(statusCode: 404, requestOptions: ro), type: DioExceptionType.badResponse));
  expect(f, isA<ServerException>());
});
```

## PR Checklist

- [ ] All repo `catch` blocks use `Failure.handle`.
- [ ] Data sources throw `ServerException` on non-success.
- [ ] Error states implement `FailureState`.
- [ ] Messages are localization keys.

## Architecture Checklist

- [ ] No raw exception crosses the data boundary.
- [ ] Single mapping point.
- [ ] Uniform UI rendering.

## References

- [07_data_layer.md](07_data_layer.md) · [09_repository_pattern.md](09_repository_pattern.md) · [15_result_pattern.md](15_result_pattern.md) · [08_presentation_layer.md](08_presentation_layer.md)

## Decision Notes

- **DN-14** SaudiGuide uses throw-based typed failures, not a functional
  `Result`/`Either`. Rationale in [15_result_pattern.md](15_result_pattern.md).

## Summary

Errors are normalized to `Failure`/`FailureType` at the repository boundary via
`Failure.handle`, propagated through use cases, caught by Cubits into error states
that implement `FailureState`, and rendered uniformly through `buildErrorListener`
with localized messages. Raw infrastructure exceptions never reach the domain or UI.
