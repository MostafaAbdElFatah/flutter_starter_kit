# 15 — Result Pattern

> How SaudiGuide represents "success or failure" and "value or cancellation".
> Two complementary mechanisms: typed failures (for errors) and `OperationResult`
> (for cancellation). No `Either`/`dartz`.

---

## Introduction

The classic "Result pattern" wraps an operation's outcome so callers handle success
and failure explicitly. SaudiGuide realizes this idea with **two** purpose-built
primitives instead of a functional `Either`:

1. **Typed failures** (`Failure`/`FailureType` + `FailureState`) — for
   success-or-error, using throw/catch across layers.
2. **`OperationResult`** (`OperationSuccess` / `OperationCanceled`) — for
   value-or-cancellation, returned by `runLatest` in the base Cubit.

Together they give explicit, type-safe outcome handling without adding a functional
error-monad dependency.

---

## Theory

There are two orthogonal outcome axes in this app:

- *Did it fail?* — handled by typed exceptions caught at the Cubit and turned into
  an error state. This keeps happy-path code linear (`await`) while still being
  exhaustive at the boundary.
- *Was it superseded?* — handled by `OperationResult`, because a canceled operation
  is neither success nor error; emitting for it would be a bug. A sealed result type
  distinguishes "canceled" from a legitimately `null` value.

Modeling these separately is clearer than overloading a single `Either<Failure, T>`
that cannot express cancellation.

---

## Architecture

```
Errors  : throw Failure / FailureType  → catch in Cubit → emit(Error: FailureState)
Cancel  : runLatest(key, future) → OperationResult { OperationSuccess<T> | OperationCanceled }
```

`OperationResult` lives in `core/common/operation_runner.dart`; failures live in
`core/infrastructure/data/errors/failure.dart`.

---

## OperationResult (real)

```dart
sealed class OperationResult {
  const OperationResult();
  bool get isCanceled;
  T requireValue<T>() {
    final self = this;
    if (self is OperationSuccess<T>) return self.value;
    throw StateError('Operation was canceled');
  }
}
final class OperationSuccess<T> extends OperationResult {
  const OperationSuccess(this._value);
  final T _value;
  @override bool get isCanceled => false;
  T get value => _value;
}
final class OperationCanceled<T> extends OperationResult {
  const OperationCanceled();
  @override bool get isCanceled => true;
}
```

Produced by `runLatest`:

```dart
final result = await runLatest<User>(AuthOperation.login, _loginUseCase(creds));
if (result.isCanceled) return;                 // superseded → do not emit
emit(AuthAuthenticated(result.requireValue<User>()));
```

For `Future<void>` operations, only `isCanceled` is meaningful:

```dart
final result = await runLatest<void>(AuthOperation.logout, _logoutUseCase(NoParams()));
if (result.isCanceled) return;
emit(const AuthUnauthenticated());
```

---

## Typed-failure "result" (real)

The error axis is expressed by throwing typed failures and catching them into an
error state:

```dart
try {
  emit(const CategoriesLoading());
  final result = await runLatest<List<Category>>(CategoriesOperation.loadCategories, _getCategoriesUseCase(const NoParams()));
  if (result.isCanceled) return;
  emit(CategoriesLoaded(categories: result.requireValue<List<Category>>()));
} catch (error) {
  emit(CategoriesError(errorMessage: error.toString())); // implements FailureState
}
```

The combination — `runLatest` for cancellation + `try/catch` for failure — is the
canonical outcome-handling shape in every Cubit.

---

## Decision: why not Either/dartz?

| Concern | `Either<Failure, T>` | SaudiGuide approach |
|---------|----------------------|---------------------|
| Error handling | `fold(onError, onOk)` everywhere | linear `await` + one `catch` at Cubit |
| Cancellation | not expressible | first-class `OperationCanceled` |
| Dependency | adds `dartz`/`fpdart` | none; only `equatable` + `async` |
| Localization | manual | `Failure.message` keys `.tr()` |
| Team familiarity | monadic style | idiomatic Dart throw/catch |

The typed-failure + `OperationResult` pairing covers both axes with no extra
dependency and stays idiomatic. (See [14_error_handling.md](14_error_handling.md).)

---

## Dependency Graph

```
UseCase ──throws Failure / returns value──► Cubit
Cubit   ──runLatest──► OperationResult (success|canceled)
Cubit   ──catch Failure──► emit(Error: FailureState)
```

## ASCII Diagram — outcome decision

```
await runLatest(key, useCase(params))
        │
        ├─ threw Failure? ──► catch ──► emit(Error implements FailureState)
        ├─ isCanceled?    ──► return (no emit)
        └─ success        ──► emit(Loaded(requireValue<T>()))
```

## Real-world Example

A user taps "Login" twice quickly. `runLatest(AuthOperation.login, …)` cancels the
first attempt; its late completion yields `OperationCanceled`, so the guard
`if (result.isCanceled) return;` prevents a stale `AuthAuthenticated` emit. If the
second attempt fails, the `catch` emits `AuthError`. Both axes handled, no `Either`.

## Best Practices

- Always `runLatest` async use-case calls and check `isCanceled` before emitting.
- Use `requireValue<T>()` only after the cancel check.
- Keep failures typed; never stringify-then-reparse errors.
- Name the operation key with a per-Cubit enum.

## Anti-patterns

- Emitting a success state without the `isCanceled` guard.
- Wrapping everything in a homegrown `Result` that duplicates `Failure`.
- Using exceptions for control flow *within* the happy path.

## Do / Don't

| Do | Don't |
|----|-------|
| `if (result.isCanceled) return;` | Emit unconditionally after await |
| `result.requireValue<T>()` | `(result as OperationSuccess).value` |
| Throw `Failure` for errors | Return sentinel error values |
| One error `catch` per intent | Nested try/catch ladders |

## Bad Example

```dart
// ❌ no cancellation handling; stale emit possible; error swallowed
final user = await _loginUseCase(creds);
emit(AuthAuthenticated(user));
```

## Refactoring Example

Wrap the call in `runLatest`, add the `isCanceled` guard and a `catch` emitting an
error state:

```dart
final result = await runLatest<User>(AuthOperation.login, _loginUseCase(creds));
if (result.isCanceled) return;
emit(AuthAuthenticated(result.requireValue<User>()));
```

## Interview Notes

- Two outcome axes: failure (typed exceptions) and cancellation (`OperationResult`).
- Sealed `OperationResult` disambiguates cancellation from a real `null` value.
- No `Either` — cancellation isn't expressible in `Either<Failure, T>`.

## Performance Notes

Cancellation via `CancelableOperation` stops stale work early, reducing wasted
network and rebuild cost.

## Security Notes

Failure messages are localized keys; no sensitive data is embedded in results.

## Testing Notes

```dart
test('canceled operation does not emit success', () async {
  // trigger two loads; assert only the latest Loaded is emitted
});
```

## PR Checklist

- [ ] Async intents use `runLatest` + `isCanceled` guard.
- [ ] `requireValue<T>()` after cancel check.
- [ ] Errors are typed `Failure`; error state implements `FailureState`.

## Architecture Checklist

- [ ] No `Either`/`dartz` introduced.
- [ ] Both outcome axes handled per intent.

## References

- [10_bloc_guidelines.md](10_bloc_guidelines.md) · [14_error_handling.md](14_error_handling.md) · [08_presentation_layer.md](08_presentation_layer.md)

## Decision Notes

- **DN-15** The "Result pattern" requested in the brief is implemented as typed
  failures (`Failure`/`FailureType` + `FailureState`) for errors and
  `OperationResult` for cancellation, deliberately avoiding a functional
  `Either`/`dartz` dependency.

## Summary

SaudiGuide expresses operation outcomes along two axes: typed failures for
success-or-error and `OperationResult` for value-or-cancellation. Cubits combine
`runLatest` (cancellation-safe) with a single `catch` (typed failure) to handle both
explicitly, without a functional error monad. This is the project's Result pattern.
