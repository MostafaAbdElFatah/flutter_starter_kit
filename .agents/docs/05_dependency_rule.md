# 05 — The Dependency Rule

> The single most important invariant in the codebase. Every architectural
> decision, review comment, and AI rule ultimately derives from this document.

---

## Introduction

The Dependency Rule states: **source code dependencies point only inward, toward
higher-level policy (the domain).** Nothing in an inner circle may know anything
about an outer circle. In SaudiGuide this reduces to three permitted directions
and a set of forbidden ones. Violations are treated as build-breaking defects, not
style preferences.

---

## Theory

Software rots when high-level policy depends on low-level detail: a UI change
forces a domain change, a backend change forces a UI change. The Dependency Rule
inverts these couplings so that details (Flutter, Dio, Hive, Firebase, JSON)
depend on policy (entities, use cases, contracts), never the reverse. The
mechanism is **Dependency Inversion**: the domain declares an interface
(`AuthRepository`), and the data layer implements it. The domain thus depends on
its own abstraction, and the concrete implementation depends on the domain.

---

## Architecture — the permitted directions

```
            ┌──────────────────────────────────────────┐
            │                 DOMAIN                     │
            │   entities • repository contracts • uses   │
            │        (depends on NOTHING outward)        │
            └───────▲───────────────────────▲───────────┘
                    │                        │
        depends on  │                        │  implements
                    │                        │
   ┌────────────────┴───────┐    ┌───────────┴────────────────┐
   │      PRESENTATION       │    │            DATA             │
   │  pages • widgets • cubit│    │ models • data_sources • impl│
   └─────────────────────────┘    └─────────────────────────────┘

Allowed:   presentation → domain
           data         → domain
           presentation → core
           data         → core/infrastructure
Forbidden: domain → presentation
           domain → data
           presentation → data
           core   → features
```

---

## Responsibilities

| Rule | Enforced where |
|------|----------------|
| Domain imports no Flutter/Dio/Hive/Firebase | Review + import audit |
| Data implements domain contracts | `@LazySingleton(as: Contract)` |
| Presentation calls use cases, not repositories | Cubit constructors take use cases |
| Core never imports features | Directory boundary |
| Errors cross boundaries as `Failure`, not raw exceptions | `Failure.handle` at data edge |

---

## Dependency Graph — concrete (auth)

```
LoginPage ─► AuthCubit ─► LoginUseCase ─► AuthRepository (contract, domain)
                                              ▲
                                              │ implements
                                   AuthRepositoryImpl (data)
                                              │
                             AuthRemoteDataSourceImpl ─► APIClient (core)
                             AuthLocalDataSourceImpl  ─► StorageService / SecureStorage (core)
```

Note the arrow into `AuthRepository` from both the use case (domain) and the impl
(data). The contract lives in domain; the impl depends up into domain. That is
inversion working.

---

## ASCII Diagram — legal vs illegal imports

```
LEGAL                                     ILLEGAL
─────                                     ───────
presentation/cubit → domain/use_cases     domain/use_cases → presentation/cubit   ❌
data/repository    → domain/repository    domain/entities  → data/models          ❌
presentation/pages → domain/entities      presentation/pages → data/models        ❌
data/data_sources  → core/infrastructure  domain/*          → package:dio/hive     ❌
```

---

## Real-world Example

The `GoRouterRefreshStream` listens to `AuthCubit.stream` to trigger redirects.
This is presentation/core wiring, and it is legal because router (core) may depend
on a feature's presentation Cubit **type** for composition at the app shell. But
`AuthCubit` itself never imports the router; it only exposes a stream. The
dependency points from the composition root inward, not from the feature outward.

---

## Code Example — inversion in practice

Domain declares the port:

```dart
// domain/repository/auth_repository.dart
abstract class AuthRepository {
  Future<User> login(LoginCredentials credentials);
}
```

Data provides the adapter, depending inward on the domain:

```dart
// data/repository/auth_repository.dart
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<User> login(LoginCredentials credentials) async {
    try {
      final result = await _remoteDataSource.login(credentials.copyWith(deviceName: await _deviceServices.getDeviceModel()));
      return _processAuthResponse(result);
    } catch (e) {
      throw Failure.handle(e); // raw errors mapped before crossing the boundary
    }
  }
}
```

The use case depends only on the contract:

```dart
@lazySingleton
class LoginUseCase extends AsyncUseCase<AuthRepository, User, LoginCredentials> {
  LoginUseCase(super.repository);
  @override
  Future<User> call(LoginCredentials credentials) => repository.login(credentials);
}
```

---

## Best Practices

- Define the domain contract **first**; write the impl second.
- Return **entities** across the domain boundary, never models.
- Map raw exceptions to `Failure` at the data edge so domain/presentation see only
  typed failures.
- Inject use cases (not repositories) into Cubits.

## Anti-patterns

- A Cubit constructor taking an `AuthRepository`.
- A domain file importing `package:dio/dio.dart` or `package:hive_ce/hive.dart`.
- A presentation file importing `features/*/data/...`.
- A model type appearing in a Cubit or widget signature.

## Do / Don't

| Do | Don't |
|----|-------|
| `Cubit(useCase)` | `Cubit(repository)` |
| `domain` imports `equatable` only | `domain` imports `dio` |
| `data` implements `domain` contract | `domain` implements anything from `data` |
| Return `User` | Return `UserModel` |

## Bad Example

```dart
// ❌ presentation importing data + calling a data source directly
import '../../data/data_source/auth_remote_data_source.dart';
class AuthCubit {
  final AuthRemoteDataSource ds; // wrong: bypasses use case + contract
}
```

## Refactoring Example

Found a Cubit holding a repository? Introduce a use case:

```
Before: LoginCubit(AuthRepository repo) { repo.login(...) }
After:  LoginCubit(LoginUseCase login) { login(LoginCredentials(...)) }
```

Add `@lazySingleton` to the new use case, regenerate DI, update the Cubit
constructor and its DI registration.

## Interview Notes

- The Dependency Rule = Dependency Inversion applied across layers.
- The domain is the *most stable* module; stable things should be depended upon,
  volatile things should depend.
- Contracts in the inner layer are the seam that makes testing and swapping
  possible.

## Performance Notes

Inversion has zero runtime cost; it is a compile-time arrangement. The only
indirection is a virtual call through the contract, which is negligible.

## Security Notes

Because domain has no I/O, it cannot leak secrets. Tokens and keys are structurally
confined to the data/core edges.

## Testing Notes

- Test a use case by mocking its repository contract.
- Test a repository impl by mocking its data sources.
- Test a Cubit by mocking its use cases.
This is only possible because dependencies flow through abstractions.

## PR Checklist

- [ ] No inward layer imports an outward layer.
- [ ] Cubits depend on use cases, not repositories or data sources.
- [ ] Domain contains no framework imports.
- [ ] Repositories return entities and wrap errors with `Failure.handle`.

## Architecture Checklist

- [ ] Contract in `domain/`, impl `@LazySingleton(as: …)` in `data/`.
- [ ] Entities cross the domain boundary; models stay in `data/`.
- [ ] Errors cross as `Failure`/`FailureType`.

## References

- [02_clean_architecture.md](02_clean_architecture.md) · [09_repository_pattern.md](09_repository_pattern.md) · [14_error_handling.md](14_error_handling.md)

## Decision Notes

- **DN-05** SaudiGuide enforces the Dependency Rule socially (review + AGENTS.md)
  rather than with a package-boundary linter today. A future improvement is to add
  an import-boundary lint. Until then, reviewers and AI agents are the enforcement.

## Summary

Dependencies point inward: presentation → domain ← data, with domain depending on
nothing. The domain owns contracts; data implements them; presentation drives use
cases. Entities cross boundaries, models do not; raw exceptions are mapped to
`Failure` before they leave the data layer. Any violation of these directions is a
defect to be fixed, not a preference to be debated.
