# PROJECT_CONTEXT.md — SaudiGuide

> Ground truth about the codebase for AI agents. Read this before generating code
> so you match reality, not a generic template. Pairs with `.agents/rules/AGENTS.md` (rules)
> and `.agents/docs/` (rationale).

---

## What the app is

**SaudiGuide** (`saudi_guide`) — a location-based discovery app for stores,
categories, products, and offers across Saudi Arabia. Features: home discovery,
search + filters, favorites, reels, notifications, store/product detail pages.

- Flutter, Dart SDK `^3.11.0`. Localized (Arabic/English, RTL/LTR) via
  `easy_localization` + `flutter_phoenix`.

---

## Architecture at a glance

- Clean Architecture, feature-first. Layers per feature: `data/`, `domain/`,
  `presentation/`. Shared infra in `core/`.
- Dependency direction: **presentation → domain ← data**. Domain is pure Dart.
- State: **Cubit** by default (`BaseCubit` + `OperationRunner`); **Bloc**
  (`BaseBloc`) for event-stream flows.
- DI: `get_it` + `injectable` (compile-time graph).
- Reference feature: **`lib/features/auth/`** — mirror it.

---

## Exact stack (as in `pubspec.yaml`)

| Concern | Package | Note |
|---|---|---|
| State | `flutter_bloc`, `bloc_concurrency`, `rxdart` | Cubit-first |
| Equality/immutability | `equatable` | **No Freezed** |
| Serialization | `json_serializable` + hand-written | in `data/models` |
| DI | `get_it`, `injectable` | generated `injection.config.dart` |
| HTTP | `dio`, `pretty_dio_logger`, `connectivity_plus` | wrapped by `APIClient` |
| Config/secrets | `envied` | obfuscated, per flavor |
| Routing | `go_router` | `part`-file routes + guards |
| Local storage | `hive_ce`, `hive_ce_flutter` | disk cache |
| Secure storage | `flutter_secure_storage` | tokens only |
| Firebase | `firebase_core`, `firebase_messaging` | Crashlytics/Analytics/RemoteConfig = roadmap |
| L10n | `easy_localization`, `intl`, `flutter_phoenix` | key-based |
| Logging | `logger` (via `Log`) | debug/non-prod only |
| Maps/location | `google_maps_flutter`, `geolocator` | isolated in services |
| Testing | `flutter_test`, `mockito`, `hive_ce_test` | + `bloc_test` recommended |
| Codegen | `build_runner` | injectable, json_serializable, hive_ce, envied |

---

## Key base classes & where they live

| Type | Path | Role |
|---|---|---|
| `AsyncUseCase<R,T,P>`, `UseCase<R,T,P>`, `NoParams` | `core/infrastructure/domain/use_cases/usecase.dart` | use-case bases |
| `BaseCubit<State>` | `core/infrastructure/presentation/cubits/base_cubit.dart` | safe emit, `runLatest`, `of` |
| `BaseBloc<Event,State>` | `core/infrastructure/presentation/blocs/base_bloc.dart` | debounce transformers |
| `OperationRunner` / `OperationResult` | `core/common/operation_runner.dart` | cancellation |
| `Failure`, `FailureType`, `ServerException`, `CacheException` | `core/infrastructure/data/errors/failure.dart` | typed errors |
| `FailureState`, `buildErrorListener` | `core/infrastructure/presentation/states/failure_state.dart` | error UI |
| `ListPaginatedState<T>` | `core/infrastructure/presentation/states/list_paginated_state.dart` | list state |
| `RemoteDataSource` (`fetch`/`getSingle`/`getList`) | `core/infrastructure/data/data_sources/remote_datasource.dart` | data source base |
| `APIClient` / `DioAPIClient` | `core/infrastructure/data/network/` | HTTP client |
| `APIEndpoint`, `HttpMethod` | `core/infrastructure/data/network/api_endpoint.dart` | endpoint value object |
| `APIInterceptor` | `core/infrastructure/data/network/api_interceptor.dart` | headers/base URL |
| `APIResponse` / `TypedAPIResponse<T>` / `ListAPIResponse<T>` / `Pagination` | `core/infrastructure/data/models/` | envelopes |
| `StorageService`/`DiskCacheService`/`SecureStorageService` | `core/infrastructure/data/storage/` | storage |
| `AppConfig`, `Environment`, envied `EnvDev/Stage/Prod` | `core/env/` | config/flavors |
| `AppRouter`, `AuthGuard`, `GoRouterRefreshStream` | `core/router/app_router.dart` | routing |
| `Log` | `core/utils/log.dart` | logging (no `print`) |
| `FirebaseService`, `FirebaseMessagingService` | `core/services/firebase/` | Firebase |

---

## Conventions that differ from generic templates

- **`pages/`** not `screens/` in presentation.
- **Equatable + hand-written serialization**, not Freezed.
- **Typed-exception errors** (`Failure`/`FailureType` + `FailureState`), not
  `Either`/`dartz`. Cancellation via `OperationResult`.
- Networking under `core/infrastructure/data/network`; config under `core/env`.
- Cubits are `@injectable` (factory); use cases/repos/data sources are
  `@lazySingleton`/`@LazySingleton(as:)`.
- Routes are `part of app_router.dart` files with `Routes`/`Router`/extension trio.
- Cubits created in **route builders** (`BlocProvider(create: di.get<Cubit>())`),
  not in pages.
- `APIEndpoint(endpoint: '/x')` auto-prefixes `/api/v1`.

---

## Feature inventory (existing)

`auth` (full reference), `categories`, `home`, `offers`, `reels`, `search`,
`favorite`, `notifications`, `settings`, `onboarding`, `items`, `ads`, `lookup`,
`main`. Some are partially implemented / stubbed (e.g. `categories` Cubit currently
returns a hardcoded list with the real use-case call commented out).

---

## Bootstrap (`main.dart` → `app.dart`)

```
main(): ensureInitialized → EasyLocalization.ensureInitialized
      → configureDependencies() (inits Hive + DI graph)
      → ErrorWidget.builder = AppErrorPage
      → runApp(EasyLocalization(Phoenix(App)))
App: MaterialApp.router(routerConfig: di.get<AppRouter>().router,
     theme/darkTheme: AppTheme, themeMode: system, ResponsiveScope, no text scaling)
```

---

## Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format . && flutter analyze && flutter test
```

---

## Known issues / roadmap (be aware)

- `AppConfig._stageEnvData` sets `environment: Environment.prod` (should be
  `stage`) — bug (`.agents/docs/24_flavors.md` DN-24).
- Active flavor is hardcoded to `Environment.dev` in `InjectionModule`; migrate to
  `--dart-define`/entry points.
- Firebase Crashlytics/Analytics/Remote Config/Auth not yet added.
- Some folders use `data_source/` (singular); prefer `data_sources/` for new code.
- Legacy filename `categories_list_Page.dart` (mixed case) — new files pure
  `snake_case`.

---

## Where to look

- Rules: `.agents/rules/AGENTS.md`. Workflow: `.agents/rules/AI_WORKFLOW.md`. New feature:
  `.agents/rules/FEATURE_TEMPLATE.md`. Bugfix: `.agents/rules/BUGFIX_WORKFLOW.md`. Refactor:
  `.agents/rules/REFACTOR_GUIDE.md`.
- Deep dives: `.agents/docs/01`–`.agents/docs/30`.
