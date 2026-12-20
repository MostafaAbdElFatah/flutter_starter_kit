# 12 — Dependency Injection

> Compile-time DI with `injectable`, resolved through `get_it`. Constructor
> injection everywhere; generated graph; no ad hoc service location in features.

---

## Introduction

Dependencies are registered with `injectable` annotations and resolved through a
single `get_it` container. The graph is generated into `injection.config.dart` by
`build_runner`. `configureDependencies()` initializes Hive and the graph at
startup. Features receive collaborators via constructor injection; the only global
accessors are the deliberately-exposed `get<T>()`, `appConfig`, `appLocaleState`,
and `dialogGuard`.

---

## Theory

DI inverts construction: a class declares what it needs in its constructor and the
container supplies it. This yields testability (swap real deps for mocks),
explicit dependencies (visible in the signature), and lifecycle control
(singleton vs factory). Compile-time generation (`injectable`) catches missing
bindings at build time rather than runtime.

---

## Architecture

```
core/di/
├── injection.dart          # configureDependencies(), get<T>(), modules, global accessors
└── injection.config.dart   # GENERATED — do not edit
```

Annotations used:
- `@injectable` — factory (new instance per resolve). Used for Cubits.
- `@lazySingleton` — single lazily-created instance. Used for services, use cases,
  repositories, data sources, endpoints, router.
- `@LazySingleton(as: Contract)` — bind an implementation to its abstract contract.
- `@module` — register third-party types injectable can't construct.

---

## Bootstrap (real)

```dart
@InjectableInit(initializerName: 'init', preferRelativeImports: true, asExtension: true)
Future<GetIt> configureDependencies() async {
  await Hive.initFlutter();
  return _getIt.init();
}

final _getIt = GetIt.instance;
T get<T extends Object>() => _getIt<T>();
bool isRegistered<T extends Object>() => _getIt.isRegistered<T>();
```

Called from `main()` before `runApp`:

```dart
await injection.configureDependencies();
```

---

## Modules (real)

Third-party dependencies are provided via `@module` classes:

```dart
@module
abstract class InjectionModule {
  @lazySingleton AppConfig get appConfig => Environment.dev.appConfig;
  @lazySingleton Connectivity get connectivity => Connectivity();
  @lazySingleton DeviceInfoPlugin get deviceInfoPlugin => DeviceInfoPlugin();
  @lazySingleton FlutterSecureStorage get flutterSecureStorage => FlutterSecureStorage();
}

@module
abstract class NetworkModule {
  @lazySingleton
  Dio dio(APIInterceptor interceptor) {
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
    ));
    dio.interceptors.add(interceptor);
    if (!kReleaseMode) dio.interceptors.add(PrettyDioLogger(requestHeader: true, requestBody: true, responseBody: true));
    return dio;
  }
}
```

> `AppConfig` is bound to `Environment.dev.appConfig`. Switching flavor changes
> this binding (see [24_flavors.md](24_flavors.md)).

---

## Registering a feature's graph

Annotate each layer's implementation; `build_runner` wires it:

```dart
@lazySingleton class AuthEndpoints { ... }                                  // endpoint provider
@LazySingleton(as: AuthRemoteDataSource) class AuthRemoteDataSourceImpl ... // data source
@LazySingleton(as: AuthLocalDataSource)  class AuthLocalDataSourceImpl  ... // data source
@LazySingleton(as: AuthRepository)       class AuthRepositoryImpl       ... // repository
@lazySingleton class LoginUseCase extends AsyncUseCase<AuthRepository, User, LoginCredentials> { ... }
@injectable  class AuthCubit extends BaseCubit<AuthState> { ... }           // factory-scoped
```

Then regenerate:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Global accessors (deliberate, limited)

```dart
final AppConfig appConfig = _getIt<AppConfig>();
AppLocaleState get appLocaleState => _getIt<AppLocaleState>();
DialogGuard get dialogGuard => _getIt<DialogGuard>();
```

Use these only where `BuildContext`-free access is genuinely needed (logging,
interceptors, dialogs). Everywhere else, inject via constructor.

---

## Scope guidance

| Register as | Use for | Example |
|-------------|---------|---------|
| `@lazySingleton` | Stateless/shared services, use cases, repos, data sources, endpoints | `LoginUseCase`, `AuthRepositoryImpl`, `DioAPIClient` |
| `@injectable` (factory) | Cubits/Blocs (per-page instance) | `AuthCubit`, `CategoriesCubit` |
| `@LazySingleton(as: X)` | Bind impl to contract | `@LazySingleton(as: APIClient) DioAPIClient` |
| `@module` | Third-party constructors | `Dio`, `Connectivity`, `FlutterSecureStorage` |

---

## Dependency Graph

```
configureDependencies()
   ├─ Hive.initFlutter()
   └─ _getIt.init()  (generated)
        ├─ InjectionModule: AppConfig, Connectivity, DeviceInfoPlugin, FlutterSecureStorage
        ├─ NetworkModule: Dio(interceptor)
        ├─ APIInterceptor, DioAPIClient(as APIClient), APIResponseParser, NetworkConnectivity
        ├─ SecureStorageService, DiskCacheService (Hive)
        ├─ Feature: Endpoints → RemoteDataSource → RepositoryImpl → UseCases → Cubit
        └─ AppRouter(AuthGuard(AuthCubit))
```

## ASCII Diagram — resolution

```
di.get<AuthCubit>()
   → new AuthCubit(loginUseCase, registerUseCase, ...)
        → LoginUseCase(AuthRepository)            (singleton)
             → AuthRepositoryImpl(remote, local, device)
                  → AuthRemoteDataSourceImpl(apiClient, connectivity, endpoints)
                       → DioAPIClient(Dio(interceptor), parser)
```

## Real-world Example

The router resolves `di.get<AuthCubit>()` inside each route builder, giving every
`LoginPage`/`RegisterPage` a fresh Cubit (factory scope) while sharing singleton
use cases and repositories underneath.

## Best Practices

- Prefer constructor injection; reserve `get<T>()` for composition roots (router
  builders, `main`).
- Bind to contracts with `@LazySingleton(as: …)`.
- Keep third-party wiring in `@module` classes.
- Regenerate DI after adding/removing injectable types.

## Anti-patterns

- `GetIt.I<Service>()` scattered inside widgets/Cubits.
- Manual `AuthRepositoryImpl(...)` construction in features.
- Editing `injection.config.dart` by hand.
- Registering Cubits as singletons (leaks state across pages).

## Do / Don't

| Do | Don't |
|----|-------|
| Constructor injection | Service-locate inside `build` |
| `@LazySingleton(as: Contract)` | Register concrete type only |
| `@injectable` Cubit | `@lazySingleton` Cubit |
| `@module` for `Dio` | `Dio()` inline in a data source |

## Bad Example

```dart
// ❌ manual graph + global lookup inside a widget
final repo = AuthRepositoryImpl(remoteDataSource: AuthRemoteDataSourceImpl(...), ...);
final cubit = GetIt.I<AuthCubit>(); // in build()
```

## Refactoring Example

Replace a hand-built object graph with annotations: add `@LazySingleton(as: …)` to
each impl, inject collaborators via the constructor, delete the manual wiring, and
run `build_runner`.

## Interview Notes

- `injectable` = compile-time registration; `get_it` = runtime container.
- Factory vs lazySingleton controls instance lifetime; Cubits are factories.
- `@module` bridges types the generator can't construct.

## Performance Notes

`lazySingleton` defers construction until first use; `Hive.initFlutter()` runs once
at startup. Avoid heavy work in constructors of singletons resolved early.

## Security Notes

`FlutterSecureStorage` and `AppConfig` (secrets) are provided through DI so tests
can substitute fakes; production secrets come from envied via `AppConfig`.

## Testing Notes

- Swap registrations in tests: register mocks before resolving, or inject mocks
  directly into the class under test (preferred).
- Prefer direct constructor injection of mocks over container manipulation.

## PR Checklist

- [ ] New injectables annotated correctly (scope + contract).
- [ ] `build_runner` re-run; `injection.config.dart` updated (committed, not edited).
- [ ] No manual graph construction in features.
- [ ] Cubits are `@injectable` (factory).

## Architecture Checklist

- [ ] Impls bound to contracts.
- [ ] Third-party deps in `@module`.
- [ ] Global accessors limited to composition roots.

## References

- [07_data_layer.md](07_data_layer.md) · [11_navigation.md](11_navigation.md) · [13_networking.md](13_networking.md) · [24_flavors.md](24_flavors.md)

## Decision Notes

- **DN-12** DI init also initializes Hive (`configureDependencies` awaits
  `Hive.initFlutter()`), so storage is ready before any lazy singleton resolves.

## Summary

DI uses `injectable` (compile-time) over `get_it` (runtime). Impls bind to
contracts via `@LazySingleton(as: …)`; Cubits are `@injectable` factories;
third-party types are provided in `@module` classes. `configureDependencies()`
initializes Hive and the generated graph. Features use constructor injection; the
few global accessors are reserved for composition roots.
