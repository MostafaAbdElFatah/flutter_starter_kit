# 06 — Domain Layer

> The stable core. This document specifies entities, repository contracts, and use
> cases as implemented in SaudiGuide.

---

## Introduction

The domain layer holds the application's business rules in pure Dart. It is the
one layer that must not change when the UI is redesigned or the backend contract
changes. It contains three artifact types: **entities**, **repository contracts**,
and **use cases**. It depends only on `equatable`, `injectable` annotations, and
the shared base classes in `core/infrastructure/domain`.

---

## Theory

Domain code encodes *what the business does*, independent of *how* it is presented
or persisted. By keeping it framework-free, we can unit-test it without a device,
reason about it without I/O, and reuse it across UIs. The domain never imports
Flutter, Dio, Hive, Firebase, or JSON.

---

## Architecture

```
domain/
├── entities/       # immutable Equatable value objects (business data)
├── repository/     # abstract contracts (ports)
└── use_cases/      # single-action orchestrators bound to a repository
```

Base support from `core/infrastructure/domain`:

- `usecase.dart` — `UseCase<R,T,P>`, `AsyncUseCase<R,T,P>`, `NoParams`.
- `entities/base_entity.dart` — `BaseEntity<T>` (id + name value object).
- `entities/pagination_params.dart`, `entities/pagination_result.dart`.

---

## Responsibilities

| Artifact | Owns | Forbidden |
|----------|------|-----------|
| Entity | Business data + invariants | JSON, API, DB, Flutter |
| Repository contract | The data operations the app needs | Implementation details, Dio |
| Use case | Exactly one business action | UI, Dio, Firebase, SharedPreferences |

---

## Folder Structure (auth domain)

```
domain/
├── entities/{user.dart, login_credentials.dart, register_credentials.dart}
├── repository/auth_repository.dart
└── use_cases/{login_usecase, register_usecase, logout_usecase,
               delete_account_usecase, is_logged_in_usecase,
               send_otp_usecase, get_authenticated_user_usecase}.dart
```

---

## Dependency Graph

```
use_cases ──► repository (contract) ──► entities
   │                                       ▲
   └──► core/infrastructure/domain/usecase (base)
```

Use cases depend on the contract and entities; nothing here depends on data or
presentation.

---

## Entity

**Purpose:** contain business data and any pure invariants. Immutable.

**Rules**
- Immutable: `final` fields, `const` constructor where feasible.
- Value equality via `Equatable` (`props`).
- No JSON, no API, no DB.
- `copyWith` when copy-mutation is needed.

**Correct**

```dart
class User extends Equatable {
  const User({required this.id, required this.email, this.name, this.avatarUrl, required this.isVerified});
  final String id;
  final String email;
  final String? name;
  final String? avatarUrl;
  final bool isVerified;
  User copyWith({String? id, String? email, String? name, String? avatarUrl, bool? isVerified}) =>
      User(id: id ?? this.id, email: email ?? this.email, name: name ?? this.name,
           avatarUrl: avatarUrl ?? this.avatarUrl, isVerified: isVerified ?? this.isVerified);
  @override
  List<Object?> get props => [id, email, name, avatarUrl, isVerified];
}
```

**Wrong**

```dart
class User {
  factory User.fromJson(Map<String, dynamic> json) => ...; // ❌ serialization in domain
  Future<User> fetch() => Dio().get(...);                   // ❌ I/O in domain
}
```

### Shared base entity

`BaseEntity<T>` provides a common `{ id, name }` value object with `copyWith` and
`props`, reused by simple lookup entities:

```dart
class BaseEntity<T> extends Equatable {
  final T id;
  final String name;
  const BaseEntity({required this.id, required this.name});
  BaseEntity copyWith({T? id, String? name}) => BaseEntity(id: id ?? this.id, name: name ?? this.name);
  @override
  List<Object?> get props => [id, name];
}
```

---

## Repository Contract

**Purpose:** declare, in domain terms, the data operations the application needs.
Entity-typed, throws `Failure` on error, no infrastructure leakage.

```dart
abstract class AuthRepository {
  Future<User> login(LoginCredentials credentials);
  Future<User> register(RegisterCredentials credentials);
  Future<void> sendOtp(String phone);
  Future<bool> isLoggedIn();
  User? getAuthenticatedUser();
  Future<void> cacheUser(User user);
  Future<void> logout();
  Future<void> deleteAccount();
}
```

Rules:
- Methods speak in entities and primitives, never DTOs.
- No `Dio`, `Response`, `Box`, or `FirebaseAuth` types in the signature.
- Errors are thrown as `Failure`/`FailureType` (see [14_error_handling.md](14_error_handling.md)).

---

## Use Case

**Purpose:** one business action. The only entry point from presentation into
domain logic.

**Rules**
- One action per class. No UI, no Dio, no Firebase, no SharedPreferences.
- Extends `AsyncUseCase<R, T, P>` or `UseCase<R, T, P>`.
- Callable (`call`). `@lazySingleton`.
- `NoParams` for parameter-less actions.

**Correct**

```dart
@lazySingleton
class LoginUseCase extends AsyncUseCase<AuthRepository, User, LoginCredentials> {
  LoginUseCase(super.repository);
  @override
  Future<User> call(LoginCredentials credentials) => repository.login(credentials);
}

@lazySingleton
class GetAuthenticatedUserUseCase extends UseCase<AuthRepository, User?, NoParams> {
  GetAuthenticatedUserUseCase(super.repository);
  @override
  User? call(NoParams params) => repository.getAuthenticatedUser();
}
```

Canonical use-case names: `LoginUseCase`, `RegisterUseCase`, `LogoutUseCase`,
`DeleteAccountUseCase`, `GetAuthenticatedUserUseCase`, `SendOtpUseCase`,
`GetCategoriesUseCase`. **Never** combine multiple actions in one use case.

### The base use-case types

```dart
abstract class AsyncUseCase<R, T, P> {
  AsyncUseCase(this._repository);
  final R _repository;
  @protected R get repository => _repository;
  Future<T> call(P params);
}

class NoParams extends Equatable {
  const NoParams();
  @override List<Object?> get props => [];
}
```

`R` = repository type, `T` = return type, `P` = params type. The repository is
constructor-injected and exposed to subclasses via the protected `repository`
getter.

---

## Value-object DTOs in domain

Request value objects (`LoginCredentials`, `RegisterCredentials`) live in
`domain/entities/` as immutable inputs. They may expose serialization helpers
(`toQueryParams()`) that are consumed **only** by data-layer endpoint providers —
the domain itself never performs I/O with them.

```dart
final class LoginCredentials {
  LoginCredentials({required this.email, required this.password, this.deviceName});
  final String email;
  final String password;
  final String? deviceName;
  LoginCredentials copyWith({String? email, String? deviceName, String? password}) =>
      LoginCredentials(email: email ?? this.email, deviceName: deviceName ?? this.deviceName, password: password ?? this.password);
  Map<String, dynamic> toQueryParams() =>
      {"email": email, "device_name": deviceName, "password": password}..removeNulls;
}
```

---

## Real-world Example

`AuthCubit.checkAuthStatus()` calls the **synchronous** `GetAuthenticatedUserUseCase`
(reading cached user) and the async use cases for `login`/`register`/`logout`.
Mixing sync and async use cases is deliberate: reading cache is synchronous,
network actions are asynchronous.

## Best Practices

- Name use cases `VerbNounUseCase`.
- Keep entities small and cohesive; split aggregates.
- Prefer `NoParams` over `void`/`null` for clarity.
- Put invariants (validation that is a business rule) in the domain, not the UI.

## Anti-patterns

- Use cases that return DTOs.
- Entities with serialization or I/O.
- Fat repositories doing orchestration that belongs in use cases.
- Use case that calls another use case (compose in the Cubit or repository instead).

## Do / Don't

| Do | Don't |
|----|-------|
| `AsyncUseCase<Repo, Entity, Params>` | `Future<Model> call()` |
| Throw `Failure` | Throw `DioException` |
| `const` entities | Mutable entities |
| One action per use case | `AuthUseCase.doEverything()` |

## Bad Example

```dart
// ❌ multiple actions + wrong return type + I/O
class AuthUseCase {
  Future<UserModel> loginAndFetchProfileAndCache(...) async { ... Dio() ... }
}
```

## Refactoring Example

Split a multi-action use case into `LoginUseCase`, `GetProfileUseCase`, and let the
Cubit sequence them:

```dart
final user = result.requireValue<User>();
await _cacheProfileUseCase(user); // sequencing lives in the Cubit, not one use case
```

## Interview Notes

- Domain is pure; that purity is what makes it testable and durable.
- `AsyncUseCase<R,T,P>` encodes the repository, return, and params as type
  parameters — a compact, testable command object.

## Performance Notes

Entities are lightweight value objects; equality via `Equatable` avoids needless
rebuilds when combined with `BlocSelector`.

## Security Notes

Domain has no secrets and no I/O; it cannot leak tokens. Validation rules
(password policy) can live here as pure functions.

## Testing Notes

```dart
test('LoginUseCase delegates to repository', () async {
  when(() => repo.login(creds)).thenAnswer((_) async => user);
  final result = await LoginUseCase(repo)(creds);
  expect(result, user);
  verify(() => repo.login(creds)).called(1);
});
```

## PR Checklist

- [ ] No framework imports in domain.
- [ ] Entities immutable + Equatable, no JSON.
- [ ] Use cases single-action, `@lazySingleton`, correct base type.
- [ ] Repository contract entity-typed.

## Architecture Checklist

- [ ] Contract precedes impl.
- [ ] Use case params modeled (`NoParams` or a value object).
- [ ] Errors are `Failure`.

## References

- [02_clean_architecture.md](02_clean_architecture.md) · [07_data_layer.md](07_data_layer.md) · [09_repository_pattern.md](09_repository_pattern.md) · [15_result_pattern.md](15_result_pattern.md)

## Decision Notes

- **DN-06** Request value objects (`LoginCredentials`) live in domain but expose
  `toQueryParams()`. This helper is a pure map transform, not I/O, so it does not
  violate purity; only the data layer consumes it.

## Summary

The domain layer is pure Dart: immutable Equatable entities, entity-typed
repository contracts, and single-action use cases built on `AsyncUseCase`/`UseCase`
with `NoParams`. It depends on nothing outward, throws `Failure` on error, and is
the anchor every other layer points to.
