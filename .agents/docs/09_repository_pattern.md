# 09 — Repository Pattern

> The seam between domain and data. Contracts in `domain/`, implementations in
> `data/`, entities in and out, `Failure` on error.

---

## Introduction

The Repository Pattern hides data-access details behind a domain-owned interface.
Use cases depend on the interface; the concrete implementation (in `data/`)
coordinates remote and local data sources and maps DTOs to entities. This is the
mechanism that makes the Dependency Rule ([05_dependency_rule.md](05_dependency_rule.md))
concrete.

---

## Theory

A repository is a **collection-like abstraction over persistence and remote
services**. Callers ask for domain entities ("give me the authenticated user")
without knowing whether the answer comes from cache, network, or both. The
repository owns the caching strategy, the source-of-truth decisions, and error
translation.

---

## Architecture

```
domain/repository/<x>_repository.dart   (abstract contract)
        ▲
        │ implements
data/repository/<x>_repository.dart      (@LazySingleton(as: <X>Repository))
        │
        ├─► remote data source (API)
        └─► local data source  (cache + secure storage)
```

---

## Responsibilities

| Concern | Owner |
|---------|-------|
| Contract definition (entity-typed) | domain |
| Implementation | data |
| Source coordination (remote vs local) | repository impl |
| DTO → entity mapping | repository impl (via model `toEntity()`) |
| Caching strategy | repository impl / local data source |
| Error translation (`Failure.handle`) | repository impl |

---

## Contract (domain)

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

Rules: entity/primitive types only; throws `Failure`; no `Dio`/`Box`/`Response`
types.

---

## Implementation (data)

```dart
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required DeviceServices deviceServices, required AuthLocalDataSource localDataSource, required AuthRemoteDataSource remoteDataSource})
      : _deviceServices = deviceServices, _localDataSource = localDataSource, _remoteDataSource = remoteDataSource;

  @override
  User? getAuthenticatedUser() => _localDataSource.getUser()?.toEntity();

  @override
  Future<User> login(LoginCredentials credentials) async {
    try {
      final deviceName = await _deviceServices.getDeviceModel();
      final result = await _remoteDataSource.login(credentials.copyWith(deviceName: deviceName));
      return _processAuthResponse(result);
    } catch (e) {
      throw Failure.handle(e);
    }
  }

  Future<User> _processAuthResponse(LoginUserModel result) async {
    await _localDataSource.saveToken(result.token);
    await _localDataSource.saveUser(result.user);
    return result.user.toEntity();
  }

  @override
  Future<void> logout() async {
    Exception? failure;
    try { await _remoteDataSource.logout(); }
    catch (e) { failure = Failure.handle(e); }
    finally { await _localDataSource.deleteUser(); } // clear session regardless
    if (failure != null) throw failure;
  }
}
```

---

## Caching strategies (as used)

| Strategy | Where | Example |
|----------|-------|---------|
| Read-through cache | `getAuthenticatedUser()` | Read cached `UserModel`, map to entity |
| Write-through on success | `_processAuthResponse` | Persist token + user after login |
| Clear-on-logout (always) | `logout()` | `finally { deleteUser() }` |
| Clear-only-on-success | `deleteAccount()` | Delete remote first, then local |

The repository decides these policies — data sources just execute.

---

## Dependency Graph

```
LoginUseCase ─► AuthRepository (contract)
                   ▲
                   │ @LazySingleton(as: AuthRepository)
             AuthRepositoryImpl
              ├─► AuthRemoteDataSource ─► APIClient ─► API
              ├─► AuthLocalDataSource  ─► StorageService / SecureStorage
              └─► DeviceServices (core)
```

## ASCII Diagram — login orchestration

```
login(credentials)
  ├─ deviceServices.getDeviceModel()
  ├─ remote.login(credentials.copyWith(deviceName))
  │     └─ getSingle<LoginUserModel> → requireData
  ├─ local.saveToken(token)   (secure storage)
  ├─ local.saveUser(userModel) (hive)
  └─ return userModel.toEntity()  → User
  catch → throw Failure.handle(e)
```

## Real-world Example

`login` enriches the request with the device model (a cross-cutting concern) before
calling remote — a perfect repository responsibility: it composes a domain input
from multiple sources without leaking that composition into the use case or UI.

## Best Practices

- Keep the contract minimal and intention-revealing.
- Map to entities inside the repository; never return models.
- Centralize error translation with `Failure.handle`.
- Encode caching/session policies here, not in data sources or Cubits.

## Anti-patterns

- Returning `TypedAPIResponse`/models to the domain.
- Putting orchestration in the Cubit that belongs in the repository.
- Letting raw `DioException` escape.
- A repository that talks to Dio directly instead of via a data source.

## Do / Don't

| Do | Don't |
|----|-------|
| `@LazySingleton(as: AuthRepository)` | Register the impl type directly |
| `model.toEntity()` | Return `UserModel` |
| `Failure.handle(e)` | Rethrow raw exceptions |
| Data source per source-of-truth | Dio inside repository |

## Bad Example

```dart
// ❌ repository returns a model and calls Dio directly
class AuthRepositoryImpl implements AuthRepository {
  Future<UserModel> login(...) async => UserModel.fromJson((await Dio().post('/login')).data);
}
```

## Refactoring Example

Introduce a local data source to add offline reads: move `Hive` access out of the
repository into `AuthLocalDataSource`, keep the caching decision in the repository.

## Interview Notes

- Repository = policy (what/when to cache, source-of-truth) + translation
  (DTO↔entity, exception→failure).
- The contract lives in domain to invert the dependency.

## Performance Notes

- Prefer cache-first reads for instant UI; refresh in background where needed.
- Use paginated data source helpers for large lists.

## Security Notes

The repository decides that tokens go to secure storage and user data to Hive; it
enforces session clearing on logout.

## Testing Notes

```dart
test('login caches token+user and returns entity', () async {
  when(() => remote.login(any())).thenAnswer((_) async => loginUserModel);
  final user = await repo.login(creds);
  verify(() => local.saveToken(loginUserModel.token)).called(1);
  verify(() => local.saveUser(loginUserModel.user)).called(1);
  expect(user, loginUserModel.user.toEntity());
});
```

## PR Checklist

- [ ] Contract in domain; impl `@LazySingleton(as: …)` in data.
- [ ] Returns entities; wraps errors with `Failure.handle`.
- [ ] Caching/session policy lives here.
- [ ] Uses data sources, not Dio directly.

## Architecture Checklist

- [ ] No model leaks to domain.
- [ ] No raw exception escapes.
- [ ] Source coordination is explicit.

## References

- [06_domain_layer.md](06_domain_layer.md) · [07_data_layer.md](07_data_layer.md) · [14_error_handling.md](14_error_handling.md) · [15_result_pattern.md](15_result_pattern.md)

## Decision Notes

- **DN-09** `logout` clears local session even if the server call fails;
  `deleteAccount` clears only on success. These asymmetric policies are intentional
  and belong in the repository.

## Summary

The repository is the domain-owned seam over data access. Contracts are
entity-typed and defined in `domain/`; implementations in `data/` coordinate remote
and local sources, own caching and session policy, map DTOs to entities, and
translate every error to `Failure`. Use cases depend on the contract; DI binds the
implementation via `@LazySingleton(as: Contract)`.
