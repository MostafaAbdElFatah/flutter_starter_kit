# 02 — Clean Architecture Guide

> The architectural contract for SaudiGuide. Read this before writing or
> reviewing any feature code. Terminology defined here is used verbatim in every
> other document and in `rules/AGENTS.md`.

---

## Introduction

Clean Architecture organizes code into concentric layers where dependencies only
ever point **inward**, toward the business rules. In SaudiGuide this is realized
as three per-feature layers — `presentation`, `domain`, `data` — supported by a
shared `core/` infrastructure module. The goal is isolation of change: a redesign
of the UI, a swap of the HTTP client, or a change to the backend contract must
each touch only one layer.

---

## Theory

Clean Architecture is a synthesis of the Dependency Inversion Principle and the
Ports & Adapters (Hexagonal) pattern:

- **Entities / business rules** sit at the center and know nothing about the
  outside world.
- **Use cases** orchestrate business rules for a single application action.
- **Interface adapters** (repositories, data sources, DTOs) translate between the
  outside world and the domain.
- **Frameworks & drivers** (Flutter, Dio, Hive, Firebase) live at the edges.

The center never imports the edges. The edges import the center. This is the
**Dependency Rule** ([05_dependency_rule.md](05_dependency_rule.md)).

---

## 1. What is Clean Architecture

A layered structure in which the **domain** is the stable core. Presentation and
data are volatile edges that depend on the domain through abstractions
(repository contracts, use cases). The domain is plain Dart: no Flutter, no Dio,
no Hive, no JSON.

## 2. Dependency Rule

```
presentation ─────────►  domain  ◄───────── data
   (imports domain)     (imports        (imports domain,
                         nothing)         implements its contracts)
```

- Domain imports: `equatable`, `injectable` annotations only (no framework logic).
- Presentation imports: domain + Flutter/bloc + `core`.
- Data imports: domain + `core/infrastructure` + Dio/Hive/Firebase.
- **Illegal:** domain importing data or presentation; presentation importing data.

## 3. Layers

### Presentation
Pages, widgets, Cubits/Blocs, UI state classes, UI-only mappers. Consumes use
cases via injected dependencies. Renders state and dispatches intents.

### Domain
Entities, repository **interfaces**, and use cases. Framework-agnostic. The only
layer that never changes when infrastructure changes.

### Data
DTO/models, remote/local data sources, repository **implementations**, endpoint
providers. Talks to `APIClient`, `StorageService`, `SecureStorageService`,
Firebase. Maps DTO ↔ entity.

## 4. Folder Structure

```
features/auth/
├── data/
│   ├── data_source/
│   │   ├── auth_remote_data_source.dart   # abstract + Impl (extends RemoteDataSource)
│   │   └── auth_local_data_source.dart    # abstract + Impl (uses storage services)
│   ├── models/
│   │   ├── user_model.dart                # DTO: fromJson/toJson/fromEntity/toEntity
│   │   ├── login_user_model.dart
│   │   └── auth_endpoint.dart             # AuthEndpoints → APIEndpoint providers
│   └── repository/
│       └── auth_repository.dart           # AuthRepositoryImpl (@LazySingleton as AuthRepository)
├── domain/
│   ├── entities/
│   │   ├── user.dart                       # Equatable, immutable, no JSON
│   │   ├── login_credentials.dart
│   │   └── register_credentials.dart
│   ├── repository/
│   │   └── auth_repository.dart            # abstract AuthRepository (contract)
│   └── use_cases/
│       ├── login_usecase.dart              # AsyncUseCase<AuthRepository, User, LoginCredentials>
│       └── ...
└── presentation/
    ├── cubit/
    │   ├── auth_cubit.dart                  # BaseCubit<AuthState>
    │   └── auth_state.dart                  # sealed AuthState
    └── pages/
        ├── login_page.dart
        └── register_page.dart
```

## 5. Entity

**Purpose:** contain business data and rules. Immutable, framework-free.

**Rules**
- Immutable (`final` fields, `const` constructor where possible).
- No JSON. No API logic. No database logic.
- Uses `Equatable` for value equality.
- Provides `copyWith` when mutation-by-copy is needed.

**Correct** (real `User` entity, `lib/features/auth/domain/entities/user.dart`):

```dart
import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    this.name,
    this.avatarUrl,
    required this.isVerified,
  });

  final String id;
  final String email;
  final String? name;
  final String? avatarUrl;
  final bool isVerified;

  User copyWith({String? id, String? email, String? name, String? avatarUrl, bool? isVerified}) =>
      User(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        isVerified: isVerified ?? this.isVerified,
      );

  @override
  List<Object?> get props => [id, email, name, avatarUrl, isVerified];
}
```

**Wrong**

```dart
class User {
  factory User.fromJson(Map<String, dynamic> json) => ...; // ❌ JSON in entity
}
```

## 6. Model (DTO)

**Purpose:** the data-layer representation that knows how to (de)serialize and how
to convert to/from an entity. Lives in `data/models/`.

**Correct** (real `UserModel`):

```dart
class UserModel {
  UserModel({required this.id, required this.email, this.name, this.avatarUrl, required this.isVerified});

  final String id;
  final String email;
  final String? name;
  final String? avatarUrl;
  final bool isVerified;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json["id"],
        email: json["email"],
        name: json["name"],
        avatarUrl: json["avatar"] ?? (json["profile"] as Map<String, dynamic>?)?["avatar"],
        isVerified: json["isVerified"] ?? false,
      );

  factory UserModel.fromEntity(User user) => UserModel(
        id: user.id, name: user.name, email: user.email,
        avatarUrl: user.avatarUrl, isVerified: user.isVerified);

  Map<String, dynamic> toJson() => {"id": id, "name": name, "email": email, "avatar": avatarUrl, "isVerified": isVerified};

  User toEntity() => User(id: id, email: email, name: name, avatarUrl: avatarUrl, isVerified: isVerified);
}
```

> **Note (DN-01):** SaudiGuide does **not** use Freezed. Models are hand-written
> immutable classes. Some inherit an entity (e.g. `CategoryModel extends
> Category`) and add serialization; others are standalone (e.g. `UserModel`).

## 7. Mapper

Mapping DTO ↔ entity happens **inside the data layer**, via `toEntity()` /
`fromEntity()` on the model. Repositories call `model.toEntity()` before returning
to the domain. No mapper ever lives in `presentation` or `domain`.

```dart
@override
User? getAuthenticatedUser() => _localDataSource.getUser()?.toEntity();
```

## 8. DTO

DTOs are the request/response shapes. `LoginCredentials` (a request DTO in this
codebase) exposes `toQueryParams()`; `LoginUserModel` is a response DTO wrapping a
`UserModel` and token. All DTOs stay in `data/` except request value objects that
are semantically domain inputs (e.g. `LoginCredentials`, `RegisterCredentials`),
which live in `domain/entities/` as pure value objects and expose serialization
helpers consumed only by data-layer endpoint providers.

## 9. Repository Interface

Defined in `domain/repository/`. Pure Dart, entity-typed, throws `Failure` on
error.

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

## 10. Repository Implementation

Lives in `data/repository/`, annotated `@LazySingleton(as: AuthRepository)`.
Coordinates data sources, maps models to entities, and wraps errors via
`Failure.handle`.

```dart
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.deviceServices, required this.localDataSource, required this.remoteDataSource});
  // ...
  @override
  Future<User> login(LoginCredentials credentials) async {
    try {
      final deviceName = await _deviceServices.getDeviceModel();
      final result = await _remoteDataSource.login(credentials.copyWith(deviceName: deviceName));
      return _processAuthResponse(result); // saves token, caches user, returns entity
    } catch (e) {
      throw Failure.handle(e);
    }
  }
}
```

## 11. Remote Data Source

Extends `RemoteDataSource` (which provides `fetch`, `getSingle`, `getList` and a
connectivity guard). Returns models, throws `ServerException` on non-success.

```dart
@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl extends RemoteDataSource implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required super.apiClient, required super.connectivity, required AuthEndpoints authEndpoints})
      : _endpoints = authEndpoints;

  @override
  Future<LoginUserModel> login(LoginCredentials credentials) async {
    final response = await getSingle<LoginUserModel>(
      target: _endpoints.login(credentials),
      mapper: LoginUserModel.fromJson,
    );
    if (response.isSuccess) return response.requireData;
    throw ServerException(response.errorMessage);
  }
}
```

## 12. Local Data Source

Wraps `DiskCacheService` (Hive) and `SecureStorageService`. Serializes models to
JSON for cache; stores tokens securely.

```dart
@LazySingleton(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const String _loginUserKey = 'auth_user_key';
  @override
  UserModel? getUser() => _storageService.getJson(key: _loginUserKey, fromJson: UserModel.fromJson);
  @override
  Future<void> saveUser(UserModel user) => _storageService.putJson(key: _loginUserKey, value: user);
}
```

## 13. UseCase

One business action. Extends `AsyncUseCase<R, T, P>` (async) or `UseCase<R, T, P>`
(sync) where `R` is the repository type, `T` the return, `P` the params. Callable.
`@lazySingleton`.

```dart
@lazySingleton
class LoginUseCase extends AsyncUseCase<AuthRepository, User, LoginCredentials> {
  LoginUseCase(super.repository);
  @override
  Future<User> call(LoginCredentials credentials) => repository.login(credentials);
}
```

Use `NoParams` for parameter-less use cases. Never combine multiple business
actions in one use case.

## 14. Bloc / Cubit

State is held by a `BaseCubit<State>` (default) or `BaseBloc<Event, State>`.
Cubits call use cases, run them through `runLatest` (cancellation-safe), and emit
sealed states.

```dart
@injectable
class AuthCubit extends BaseCubit<AuthState> {
  void login({required String email, required String password}) async {
    try {
      emit(const AuthLoading());
      final result = await runLatest<User>(
        AuthOperation.login,
        _loginUseCase(LoginCredentials(email: email, password: password)),
      );
      if (result.isCanceled) return;
      emit(AuthAuthenticated(result.requireValue<User>()));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
```

See [10_bloc_guidelines.md](10_bloc_guidelines.md) and [19_state_management.md](19_state_management.md).

## 15. UI

Widgets read state (`BlocBuilder`/`BlocSelector`), dispatch intents
(`context.read<AuthCubit>().login(...)`), and show failures via
`buildErrorListener`. No business logic in `build`. See
[08_presentation_layer.md](08_presentation_layer.md) and [18_widget_guidelines.md](18_widget_guidelines.md).

## 16. Navigation

Centralized in `core/router` using go_router with per-feature `part` files, route
constant classes (`AuthRoutes`), router lists (`AuthRouter.routes`), and typed
`GoRouter` extensions (`goToLogin()`). See [11_navigation.md](11_navigation.md).

## 17. Dependency Injection

`injectable` annotations + generated `injection.config.dart`, resolved through
`get_it`. `configureDependencies()` initializes Hive and the graph. See
[12_dependency_injection.md](12_dependency_injection.md).

## 18. Error Handling

Low-level exceptions are mapped to `Failure`/`FailureType` in the data layer via
`Failure.handle`. Raw exceptions never reach domain or UI. See
[14_error_handling.md](14_error_handling.md).

## 19. Result Pattern

Expressed as typed failures + `FailureState` (for presentation) and
`OperationResult` (for cancellation). No `Either`/`dartz`. See
[15_result_pattern.md](15_result_pattern.md).

## 20. Testing

Unit-test use cases, repositories, and data sources with `mockito`. Test Cubits by
asserting emitted state sequences. See [20_testing.md](20_testing.md).

## 21. Best Practices

- Keep domain pure; if you import Flutter/Dio into `domain/`, stop.
- Map to entities at the repository boundary, never later.
- One use case = one verb (Login, GetProfile, DeleteAccount).
- Prefer composition (mixins like `OperationRunner`) over inheritance chains.

## 22. Common Mistakes

- Returning `UserModel` from a repository instead of `User`.
- Throwing raw `DioException` out of the data layer.
- Cubit calling `Dio`/`Hive` directly.
- Entity with a `fromJson` factory.

## 23. Code Examples

The `auth` feature is the complete, compilable reference implementation. Mirror
its file layout, naming, and layering for any new feature.

## 24. Feature Creation Checklist

See [28_feature_checklist.md](28_feature_checklist.md) and
[rules/FEATURE_TEMPLATE.md](../rules/FEATURE_TEMPLATE.md) for the full step list.

---

## Architecture (ASCII summary)

```
Presentation
   ↓ (intent)
Cubit / Bloc
   ↓ call
UseCase
   ↓
Repository (contract in domain)
   ↓ implemented by
RepositoryImpl (data)
   ↓
RemoteDataSource / LocalDataSource
   ↓
APIClient (Dio) / StorageService (Hive) / SecureStorage
   ↓
API / Disk / Keychain
```

## Do / Don't

| Do | Don't |
|----|-------|
| Domain returns entities | Domain returns DTOs |
| `Failure.handle(e)` at data boundary | Raw `DioException` upward |
| Repository interface in domain | Repository interface in data |
| Use case per action | God use case |

## Interview Notes

- The domain layer is the **stable dependency**; everything volatile depends on it.
- Repository contracts invert the dependency so domain does not know about data.
- The mapper direction is always DTO → entity when reading, entity → DTO when
  writing, and both happen in `data/`.

## Performance / Security / Testing Notes

- **Performance:** parsing is isolate-offloaded; entities are cheap value objects.
- **Security:** domain has no secrets; data layer isolates tokens and keys.
- **Testing:** the contract-based design lets you mock `AuthRepository` to test a
  Cubit, or mock `AuthRemoteDataSource` to test `AuthRepositoryImpl`.

## PR Checklist / Architecture Checklist

- [ ] No layer imports a layer above it.
- [ ] Entities immutable and JSON-free; DTOs in `data/`.
- [ ] Repository contract in `domain/`, impl `@LazySingleton(as: …)` in `data/`.
- [ ] Use cases single-action; Cubit emits sealed states.
- [ ] Errors are `Failure`/`FailureType`.

## References

- [01_project_overview.md](01_project_overview.md)
- [05_dependency_rule.md](05_dependency_rule.md)
- [06_domain_layer.md](06_domain_layer.md) · [07_data_layer.md](07_data_layer.md) · [08_presentation_layer.md](08_presentation_layer.md)

## Summary

Clean Architecture in SaudiGuide means a pure domain core, a volatile data edge
that implements domain contracts, and a presentation edge that drives use cases.
Dependencies point inward only. Entities are immutable Equatable value objects;
models/DTOs and mapping stay in `data/`; use cases are single-action; errors are
typed failures. The `auth` feature is the reference. Deviations are architecture
bugs, not style choices.
