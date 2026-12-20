# 07 — Data Layer

> DTOs, endpoints, data sources, and repository implementations. This is the only
> layer permitted to touch Dio, Hive, secure storage, JSON, and Firebase.

---

## Introduction

The data layer implements the domain's repository contracts. It fetches from the
network, reads/writes cache and secure storage, (de)serializes JSON, and maps
between DTO/models and domain entities. Everything I/O-related lives here or in
`core/infrastructure/data`.

---

## Theory

The data layer is an **adapter**: it translates the messy outside world (JSON
shapes, HTTP status codes, cache keys, platform storage) into the clean domain
world (entities, typed failures). It is deliberately volatile — when the backend
changes a field name, only a `fromJson` here changes.

---

## Architecture

```
data/
├── models/
│   ├── <x>_model.dart          # DTO: fromJson/toJson/fromEntity/toEntity
│   └── <x>_endpoint.dart       # <X>Endpoints → APIEndpoint providers (@lazySingleton)
├── data_sources/
│   ├── <x>_remote_data_source.dart   # abstract + Impl extends RemoteDataSource
│   └── <x>_local_data_source.dart    # abstract + Impl using StorageService/SecureStorage
└── repository/
    └── <x>_repository.dart     # <X>RepositoryImpl (@LazySingleton as <X>Repository)
```

Shared base from `core/infrastructure/data`:

- `data_sources/remote_datasource.dart` — `fetch`, `getSingle`, `getList`, connectivity guard.
- `network/` — `APIClient`, `DioAPIClient`, `APIEndpoint`, `APIInterceptor`, `APIResponseParser`.
- `models/` — `APIResponse`, `TypedAPIResponse<T>`, `ListAPIResponse<T>`, `Pagination`, `BaseModel<T>`.
- `errors/` — `Failure`, `FailureType`, exceptions.
- `storage/` — `StorageService`, Hive/memory/secure impls.

---

## Responsibilities

| Artifact | Owns | Forbidden |
|----------|------|-----------|
| Model (DTO) | JSON (de)serialization, DTO↔entity mapping | Business rules, UI |
| Endpoint provider | `APIEndpoint` construction for the feature | HTTP calls |
| Remote data source | API calls via base `fetch/getSingle/getList` | UI, navigation |
| Local data source | Cache + secure storage access | Networking |
| Repository impl | Orchestrate sources, map to entities, wrap errors | UI, direct widget access |

---

## Model (DTO)

### JSON parsing — use the `JsonParsing` extension

DTO `fromJson` factories parse fields through the `JsonParsing` extension on
`Map<String, dynamic>` (`lib/core/extensions/iterable/json_parsing_extensions.dart`),
**never** raw `json['key'] as T` casts. The helpers coerce types, trim strings,
and apply safe defaults, so a shape drift on the backend degrades gracefully
instead of throwing at the call site.

```dart
factory AdvertisementModel.fromJson(Map<String, dynamic> json) => AdvertisementModel(
      id: json.getInt('id'),
      title: json.getString('title'),
      text: json.getString('text'),
      image: json.getString('image'),
      type: json.getEnum('type', AdvertisementType.fromValue),
      actionPayload: json.getObjectOrNull('action_payload', ActionPayloadModel.fromJson),
      targetableType: json.getEnumOrNull('targetable_type', TargetableType.fromValue),
      targetable: json.getObjectOrNull('targetable', TargetableModel.fromJson),
    );
```

Helper cheat-sheet (each has an `*OrNull` nullable variant where noted):

| Helper | Returns | Missing/invalid |
|--------|---------|-----------------|
| `getInt(key)` / `getIntOrNull` | `int` | default `0` / `null` |
| `getDouble(key)` / `getDoubleOrNull` | `double` | default `0.0` / `null` |
| `getString(key)` / `getStringOrNull` | `String` (trimmed) | default `'N/A'` / `null` |
| `getBool(key)` / `getBoolOrNull` | `bool` (parses `"true"`) | default `false` / `null` |
| `getDateTime(key)` / `getDateTimeOrNull` | `DateTime` (epoch or ISO) | `DateTime(2000)` / `null` |
| `getEnum(key, fromValue)` / `getEnumOrNull` | enum via factory | throws / `null` |
| `getObject(key, fromJson)` / `getObjectOrNull` | nested DTO | throws / `null` |
| `getMap(key)` | `Map<String,dynamic>?` | `null` |
| `getList<T>(key)` | `List<T>` of primitives | `[]` |
| `getTypedList<T>(key, fromJson)` | `List<T>` of DTOs | `[]` |

Two valid shapes exist in the codebase:

**1. Standalone DTO** (`UserModel`) — not an entity subclass:

```dart
class UserModel {
  UserModel({required this.id, required this.email, this.name, this.avatarUrl, required this.isVerified});
  final String id; final String email; final String? name; final String? avatarUrl; final bool isVerified;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json.getString('id'),
        email: json.getString('email'),
        name: json.getStringOrNull('name'),
        avatarUrl: json.getStringOrNull('avatar'),
        isVerified: json.getBool('isVerified'));

  factory UserModel.fromEntity(User user) =>
      UserModel(id: user.id, name: user.name, email: user.email, avatarUrl: user.avatarUrl, isVerified: user.isVerified);

  Map<String, dynamic> toJson() => {"id": id, "name": name, "email": email, "avatar": avatarUrl, "isVerified": isVerified};
  User toEntity() => User(id: id, email: email, name: name, avatarUrl: avatarUrl, isVerified: isVerified);
}
```

**2. Entity-extending DTO** (`CategoryModel extends Category`) — adds only
serialization on top of the entity:

```dart
class CategoryModel extends Category {
  const CategoryModel({required super.label, required super.icon, required super.accentColor});
  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        label: json.getString('label'),
        icon: json.getStringOrNull('icon'),
        accentColor: json.getStringOrNull('accentColor'));
  factory CategoryModel.fromEntity(Category e) => CategoryModel(label: e.label, icon: e.icon, accentColor: e.accentColor);
  Map<String, dynamic> toJson() => {'label': label, 'icon': icon, 'accentColor': accentColor};
  Category toEntity() => Category(label: label, icon: icon, accentColor: accentColor);
}
```

> **DN-01 (no Freezed):** DTOs are hand-written. If `json_serializable` is used,
> keep annotations and generated `*.g.dart` in `data/models`. Entities never carry
> serialization — models do.

Response wrapper DTOs like `LoginUserModel` (Equatable) bundle a `UserModel` and a
token:

```dart
class LoginUserModel extends Equatable {
  const LoginUserModel({required this.user, required this.token});
  final UserModel user; final String token;
  factory LoginUserModel.fromJson(Map<String, dynamic> json) =>
      LoginUserModel(user: UserModel.fromJson(json.getMap('user') ?? const {}), token: json.getString('token'));
  @override List<Object?> get props => [user, token];
}
```

---

## Endpoint Provider

Each feature centralizes its endpoints in a `@lazySingleton` provider returning
`APIEndpoint` values. Never inline URL strings in data sources.

```dart
@lazySingleton
class AuthEndpoints {
  APIEndpoint sendOtp(String phone) => APIEndpoint(endpoint: '/request-otp', method: HttpMethod.post, body: {"phone": phone});
  APIEndpoint login(LoginCredentials c) => APIEndpoint(endpoint: '/login', method: HttpMethod.post, body: c.toQueryParams());
  APIEndpoint register(RegisterCredentials c) => APIEndpoint(endpoint: '/register', method: HttpMethod.post, body: c.toQueryParams());
  APIEndpoint logout() => APIEndpoint(endpoint: '/logout', method: HttpMethod.post);
  APIEndpoint deleteAccount() => APIEndpoint(endpoint: '/delete-profile', method: HttpMethod.post);
}
```

`APIEndpoint(endpoint: '/login', ...)` auto-prefixes `/api/v1`. Use
`APIEndpoint.custom(...)` to skip versioning and `APIEndpoint.fullUrl(...)` for
absolute URLs.

---

## Remote Data Source

Extend `RemoteDataSource` to get connectivity checks + typed helpers. Return
models; throw `ServerException(response.errorMessage)` on non-success.

```dart
@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl extends RemoteDataSource implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required super.apiClient, required super.connectivity, required AuthEndpoints authEndpoints})
      : _endpoints = authEndpoints;
  final AuthEndpoints _endpoints;

  @override
  Future<LoginUserModel> login(LoginCredentials credentials) async {
    final response = await getSingle<LoginUserModel>(target: _endpoints.login(credentials), mapper: LoginUserModel.fromJson);
    if (response.isSuccess) return response.requireData;
    throw ServerException(response.errorMessage);
  }

  @override
  Future<void> logout() async {
    final response = await fetch<APIResponse>(target: _endpoints.logout(), mapper: APIResponse.fromJson);
    if (response.isSuccess) return;
    throw ServerException(response.errorMessage);
  }
}
```

Base helpers:
- `fetch<T>(target, mapper)` — raw typed fetch (used for `APIResponse` and custom).
- `getSingle<T>(target, mapper)` — wraps `TypedAPIResponse<T>`.
- `getList<T>(target, mapper)` — wraps `ListAPIResponse<T>`.
All perform `_ensureConnectivity()` first, throwing `FailureType.noInternetConnection`.

---

## Local Data Source

Wrap `DiskCacheService` (Hive) and `SecureStorageService`. Serialize models via
`putJson`/`getJson`. Never store tokens in Hive — use secure storage.

```dart
@LazySingleton(as: AuthLocalDataSource)
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  static const String _loginUserKey = 'auth_user_key';
  @override UserModel? getUser() => _storageService.getJson(key: _loginUserKey, fromJson: UserModel.fromJson);
  @override Future<void> saveUser(UserModel u) => _storageService.putJson(key: _loginUserKey, value: u);
  @override Future<String?> getToken() => _secureStorageService.getToken();
  @override Future<void> saveToken(String t) => _secureStorageService.saveToken(t);
  @override Future<void> deleteUser() async { await _storageService.delete(_loginUserKey); await _secureStorageService.deleteToken(); }
}
```

---

## Repository Implementation

Orchestrates sources, maps DTO → entity, wraps every error with `Failure.handle`.

```dart
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<User> login(LoginCredentials credentials) async {
    try {
      final deviceName = await _deviceServices.getDeviceModel();
      final result = await _remoteDataSource.login(credentials.copyWith(deviceName: deviceName));
      return _processAuthResponse(result); // saveToken + saveUser, returns result.user.toEntity()
    } catch (e) {
      throw Failure.handle(e);
    }
  }

  @override
  User? getAuthenticatedUser() => _localDataSource.getUser()?.toEntity();
}
```

---

## Dependency Graph

```
repository(impl) ─► remote data source ─► APIClient (Dio) ─► API
        │          └► local data source ─► StorageService (Hive) / SecureStorage
        └► models (fromJson/toEntity) ─► entities (returned to domain)
```

## ASCII Diagram — read path

```
RepositoryImpl.getX()
  → remoteDataSource.getX()
     → getSingle<XModel>(endpoint, XModel.fromJson)
        → base.fetch() → _ensureConnectivity() → apiClient.fetch()
           → Dio → API → JSON
        ← TypedAPIResponse<XModel>
     ← XModel (response.requireData)
  ← model.toEntity()  → X (entity) returned to use case
```

## Real-world Example

`logout()` in the repository always clears local session in a `finally`, even if
the server call fails, then rethrows the failure. `deleteAccount()` deliberately
does **not** clear local session on failure. These are business decisions living in
the repository, not the data sources.

## Best Practices

- One endpoint provider per feature; no inline URLs.
- Return `response.requireData` only after `isSuccess`.
- Map to entities before returning from the repository.
- Keep cache keys as private `static const` in the local data source.

## Anti-patterns

- Returning `TypedAPIResponse`/models from the repository.
- Storing tokens in Hive.
- Business branching inside data sources (belongs in repository).
- `fromJson` on entities.
- Raw `json['key'] as T` casts in `fromJson` — use the `JsonParsing` helpers instead.

## Do / Don't

| Do | Don't |
|----|-------|
| `model.toEntity()` at repo boundary | Return `UserModel` |
| `getSingle<T>` / `getList<T>` | Hand-roll Dio in the feature |
| `SecureStorage` for tokens | `Hive` for tokens |
| `Failure.handle(e)` | Let `DioException` escape |

## Bad Example

```dart
// ❌ data source doing UI + returning entity + inline URL
final res = await Dio().get('https://api/login'); // no versioning, no interceptor, no connectivity
return User(...);                                  // entity built in data source, no mapping discipline
```

## Refactoring Example

Replace an inline Dio call in a feature with the base pattern: add an `XEndpoints`
provider, extend `RemoteDataSource`, and call `getList`/`getSingle`. Delete the raw
`Dio()` instantiation.

## Interview Notes

- The data layer is the volatile adapter; the domain is the stable core.
- `getSingle`/`getList` standardize response envelope handling and pagination.

## Performance Notes

- Parsing runs in an isolate via `IsolateAPIResponseParser`.
- Prefer `getList` with `PaginationParams` for large collections.

## Security Notes

- Tokens: secure storage only, base64-wrapped.
- API key + bearer added by `APIInterceptor`, not by data sources.
- Strip nulls from bodies (`removeWhere((k,v)=>v==null)` in the client).

## Testing Notes

- Test the repository with mocked data sources.
- Test the data source with a mocked `APIClient`.
- Use `hive_ce_test` for local data source tests.

## PR Checklist

- [ ] DTOs in `data/models`, endpoints centralized.
- [ ] Data source extends `RemoteDataSource`; connectivity handled by base.
- [ ] Repository maps to entities and wraps errors.
- [ ] Tokens via secure storage; cache via Hive.

## Architecture Checklist

- [ ] No entity carries JSON.
- [ ] No model escapes to domain/presentation.
- [ ] `@LazySingleton(as: Contract)` on impls.

## References

- [06_domain_layer.md](06_domain_layer.md) · [09_repository_pattern.md](09_repository_pattern.md) · [13_networking.md](13_networking.md) · [14_error_handling.md](14_error_handling.md) · [22_security.md](22_security.md)

## Decision Notes

- **DN-07a** Two model styles coexist (standalone DTO and entity-extending model).
  Prefer standalone DTOs when the API shape diverges from the entity; extend the
  entity when the DTO is a pure superset with serialization.
- **DN-07b** `LoginCredentials.toQueryParams()` is consumed only by `AuthEndpoints`.

## Summary

The data layer implements domain contracts using DTOs, endpoint providers, and
data sources built on the shared `RemoteDataSource`/`APIClient` base. It maps
DTO→entity at the repository boundary, wraps all errors with `Failure.handle`,
stores tokens securely and other data in Hive, and never lets a model or raw
exception cross into the domain.
