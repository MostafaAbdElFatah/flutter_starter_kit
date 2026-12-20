# 01 — Project Overview

> Canonical engineering reference for the **SaudiGuide** Flutter application.
> This document is the entry point to the `docs/` knowledge base. Every other
> document assumes the terminology, layer names, and conventions defined here.

---

## Introduction

SaudiGuide (`saudi_guide`) is a smart, location-based mobile application that lets
users explore stores, categories, products, and exclusive offers across the
Kingdom of Saudi Arabia. Core user journeys include home discovery, advanced
search with filters, favorites, reels, notifications, and detailed store/product
pages.

This documentation package is an **enterprise knowledge base**. It exists to:

- Teach engineers (junior to staff) how the system is built and why.
- Define non-negotiable engineering standards.
- Give AI coding agents (Claude Code, Codex, Cursor, GitHub Copilot) precise,
  machine-followable rules so generated code matches the existing codebase.

It is not a tutorial, blog, or course. Read it as official engineering
documentation. When any AI agent or human is unsure how to implement something,
the answer is here or in a cross-referenced document — not invented.

> **Source of truth precedence:** `rules/AGENTS.md` and the root `AGENTS.md` are the
> canonical rule files for AI agents. The `docs/` set is the detailed rationale
> and reference behind those rules. If a `docs/` example ever contradicts
> `AGENTS.md`, `AGENTS.md` wins and the doc must be corrected.

---

## Theory

SaudiGuide is built on **Clean Architecture** with a **feature-first** folder
structure. The two ideas combine into one principle that governs every file in
`lib/`:

> **Business rules do not depend on frameworks, UI, networking, or storage.
> Everything points inward toward the domain.**

The application is split into three layers per feature — `presentation`,
`domain`, and `data` — plus a shared `core/` module that provides the
infrastructure every feature reuses (networking, storage, DI, routing, base
classes, theming, utilities).

State is managed with **Cubit** (the project's default) on top of a project
`BaseCubit`, with **Bloc** available for event-driven flows that need
debouncing/concurrency transformers. Dependency injection is compile-time
generated via **injectable** and resolved through **get_it**.

---

## Technology Stack (as implemented)

The stack below reflects `pubspec.yaml` as it exists in the repository. Where the
original enterprise brief named a different tool, the **actual** choice is
documented and is the one AI agents must follow.

| Concern              | Package(s) in use                                             | Notes |
|----------------------|--------------------------------------------------------------|-------|
| SDK                  | Flutter (Dart SDK `^3.11.0`)                                  | Null-safe, latest stable. |
| State management     | `flutter_bloc`, `bloc`, `bloc_concurrency`, `rxdart`         | Cubit-first; Bloc for event streams. |
| Value equality       | `equatable`                                                  | **Immutable models use Equatable, not Freezed.** |
| Serialization        | `json_serializable` + hand-written `fromJson`/`toJson`       | Freezed is **not** a dependency. |
| Dependency injection | `get_it`, `injectable` (+ `injectable_generator`)            | Compile-time graph. |
| Networking           | `dio`, `pretty_dio_logger`, `connectivity_plus`             | Wrapped by `APIClient`/`DioAPIClient`. |
| Config / secrets     | `envied` (+ `envied_generator`)                             | Obfuscated env vars per flavor. |
| Routing              | `go_router`                                                 | Declarative, guard-based. |
| Local storage        | `hive_ce`, `hive_ce_flutter`                               | Disk cache via `StorageService`. |
| Secure storage       | `flutter_secure_storage`                                   | Tokens only. |
| Firebase             | `firebase_core`, `firebase_messaging`                       | Messaging live; Crashlytics/Analytics/Remote Config are roadmap. |
| Localization         | `easy_localization`, `flutter_phoenix`, `intl`             | Key-based, RTL/LTR, hot locale restart. |
| Logging              | `logger` (wrapped by `Log`)                                | Debug/non-prod only; never `print`. |
| Maps / location      | `google_maps_flutter`, `geolocator`                        | Isolated in services. |
| Media / UI           | `cached_network_image`, `flutter_svg`, `shimmer`, `video_player`, etc. | Shared components in `core/components`. |
| Testing              | `flutter_test`, `mockito`, `hive_ce_test`                  | Unit + widget. |
| Codegen              | `build_runner`                                             | Runs injectable, json_serializable, hive_ce, envied. |

> **Firebase scope note (Decision Notes below):** the enterprise brief lists
> Firebase Auth, Crashlytics, Analytics, and Remote Config. Today only
> `firebase_core` and `firebase_messaging` are wired. See
> [23_firebase.md](23_firebase.md) for the current implementation and the
> migration path to the full suite.

---

## Architecture (high level)

```
┌──────────────────────────────────────────────────────────────────────┐
│                               PRESENTATION                             │
│   pages/ • widgets/ • cubit|bloc (BaseCubit / BaseBloc)               │
│   - Renders state, dispatches intents. No business logic.             │
└───────────────┬──────────────────────────────────────────────────────┘
                │ depends on (calls) ↓
┌───────────────▼──────────────────────────────────────────────────────┐
│                                 DOMAIN                                  │
│   entities/ • repository/ (contracts) • use_cases/                    │
│   - Pure Dart. Framework-agnostic. Knows nothing of JSON, Dio, Hive.  │
└───────────────▲──────────────────────────────────────────────────────┘
                │ implemented by ↑ (data depends on domain)
┌───────────────┴──────────────────────────────────────────────────────┐
│                                  DATA                                   │
│   models/ (DTOs) • data_source(s)/ • repository/ (impl) • endpoints   │
│   - Talks to APIClient, Storage, Firebase. Maps DTO ↔ Entity.         │
└──────────────────────────────────────────────────────────────────────┘

                 ▲ both presentation & data consume ▲
┌──────────────────────────────────────────────────────────────────────┐
│                                  CORE                                   │
│   infrastructure (network, storage, base classes) • di • router       │
│   services • theme • components • extensions • env • utils            │
└──────────────────────────────────────────────────────────────────────┘
```

The dependency rule is strict and one-directional: **presentation → domain** and
**data → domain**. Domain depends on nothing outside itself. See
[05_dependency_rule.md](05_dependency_rule.md).

---

## Responsibilities

| Layer / module | Owns | Must never contain |
|----------------|------|--------------------|
| `presentation` | Pages, widgets, Cubits/Blocs, UI states, UI mappers. | Networking, Firebase, JSON, repositories called directly. |
| `domain`       | Entities, repository contracts, use cases. | Dio, Hive, JSON, Flutter widgets, `injectable` impls. |
| `data`         | DTO/models, data sources, repository implementations, endpoints. | UI, navigation, widget code. |
| `core`         | Shared infrastructure, DI, routing, theme, components, services. | Feature-specific business rules. |

---

## Folder Structure (top level)

```
lib/
├── main.dart                # Bootstrap: init localization, DI, run App
├── app.dart                 # MaterialApp.router + theme + localization wiring
├── core/                    # Shared, cross-feature infrastructure
│   ├── infrastructure/      # data/ domain/ presentation/ base classes
│   ├── di/                  # injection.dart + injection.config.dart (generated)
│   ├── router/              # go_router setup, per-feature route parts
│   ├── env/                 # envied config + Environment/AppConfig
│   ├── services/            # firebase, notification, location, device, permissions
│   ├── network/ (in infra)  # APIClient, DioAPIClient, interceptor, parser
│   ├── theme/               # AppTheme (light/dark)
│   ├── components/          # shared widgets (buttons, dialogs, scaffolds…)
│   ├── constants/           # AppConstants, AppColors
│   ├── extensions/          # context, datetime, iterable, strings, theme…
│   ├── utils/               # Log, responsive, validators
│   └── assets/              # LocalizationKeys, asset path constants
└── features/
    └── <feature_name>/
        ├── data/            # models/, data_source(s)/, repository/, *_endpoint
        ├── domain/          # entities/, repository/, use_cases/
        └── presentation/    # cubit/, pages/, widgets/
```

Full detail: [04_folder_structure.md](04_folder_structure.md).

---

## Dependency Graph (module level)

```
main.dart ─► app.dart ─► core/di (configureDependencies)
                          │
   ┌──────────────────────┼───────────────────────────┐
   ▼                      ▼                            ▼
core/router          core/infrastructure          core/services
(go_router)          (network, storage, base)     (firebase, location…)
   │                      ▲            ▲
   │                      │            │
features/*/presentation ──┘            │
   │  (Cubit → UseCase)                │
   ▼                                   │
features/*/domain  ◄───────────────────┘
   ▲                (data implements domain contracts)
   │
features/*/data (Repository impl → RemoteDataSource → APIClient)
```

---

## ASCII Diagram — request lifecycle (login example)

```
LoginPage (widget)
   │ context.read<AuthCubit>().login(email, password)
   ▼
AuthCubit (BaseCubit)         emit(AuthLoading)
   │ _loginUseCase(LoginCredentials(...))  via runLatest()
   ▼
LoginUseCase (AsyncUseCase)   call(params) → repository.login(...)
   │
   ▼
AuthRepositoryImpl (data)     try { remote.login() } catch → Failure.handle(e)
   │
   ▼
AuthRemoteDataSourceImpl      getSingle<LoginUserModel>(endpoint, mapper)
   │
   ▼
DioAPIClient.fetch → Dio → API   (X-Api-Key, Bearer, Accept-Language injected)
   │
   ▼
APIResponseParser (isolate) → LoginUserModel → UserModel.toEntity() → User
   ▲
   │ success → emit(AuthAuthenticated(user)) ; failure → emit(AuthError(msg))
LoginPage rebuilds via BlocBuilder / BlocListener
```

---

## Best Practices

- **Do** keep each layer ignorant of the layers above it. Domain is the anchor.
- **Do** reuse `core/infrastructure` base classes (`BaseCubit`, `BaseBloc`,
  `AsyncUseCase`, `RemoteDataSource`, `StorageService`) before writing new plumbing.
- **Do** centralize routes, localization keys, colors, and asset paths.
- **Do** map DTO ↔ entity inside the data layer only.
- **Do** wrap all raw errors with `Failure.handle(e)` in repositories.

## Anti-patterns

- **Don't** call Dio, Hive, or Firebase from widgets or Cubits.
- **Don't** put `fromJson`/`toJson` on entities.
- **Don't** leak DTOs/models into domain or presentation.
- **Don't** bypass use cases and call repositories from the UI.
- **Don't** hardcode user-facing strings or route paths.

---

## Do / Don't (quick table)

| Do | Don't |
|----|-------|
| `UI → Cubit → UseCase → Repository → DataSource → APIClient` | `UI → Dio` |
| `Model.fromJson(...)` in `data/` | `Entity.fromJson(...)` |
| `UseCase → Repository → FirebaseService` | `Cubit → Firebase` |
| `emit(AuthAuthenticated(user))` | `setState` for business state |
| Constructor injection via `injectable` | `GetIt.I<T>()` ad hoc inside widgets |

---

## Examples

Correct call path (from the real `AuthCubit`):

```dart
final result = await runLatest<User>(
  AuthOperation.login,
  _loginUseCase(LoginCredentials(email: email, password: password)),
);
if (result.isCanceled) return;
emit(AuthAuthenticated(result.requireValue<User>()));
```

## Bad Examples

```dart
// ❌ Networking + business logic inside a widget.
onPressed: () async {
  final res = await Dio().post('/login', data: {...}); // wrong layer
  setState(() => _user = res.data['user']);             // wrong state model
}
```

## Refactoring Examples

Before (logic in widget) → After (logic behind Cubit → UseCase → Repository) is
covered end-to-end in [30_common_mistakes.md](30_common_mistakes.md) and
[REFACTOR_GUIDE](../rules/REFACTOR_GUIDE.md).

---

## Code Samples

The canonical, complete feature reference used throughout this documentation is
the **`auth`** feature (`lib/features/auth/`). It demonstrates every layer:
entities, credentials, repository contract + impl, remote/local data sources,
endpoints, models, use cases, Cubit, and pages. When in doubt, mirror `auth`.

---

## Interview Notes

- *Why Clean Architecture here?* Testability and change isolation: swapping Dio
  for another client, or the API shape, touches only `data/`.
- *Why Cubit over Bloc by default?* Lower ceremony for request/response screens;
  Bloc is reserved for event-stream concerns (search debounce, pagination).
- *Why Equatable instead of Freezed?* The team standardized on hand-written
  immutable models + Equatable to avoid codegen coupling on model classes and to
  keep `fromJson` mapping explicit. See [07_data_layer.md](07_data_layer.md).

## Performance Notes

- JSON parsing is offloaded to an isolate by `IsolateAPIResponseParser`.
- Lists use pagination (`PaginationParams`, `PaginatedResult`, `ListPaginatedState`).
- Rebuild scope is minimized with `BlocSelector`/`BlocBuilder` placement.

## Security Notes

- Secrets live in obfuscated `envied` fields, never in source constants.
- Tokens live only in `flutter_secure_storage`, base64-wrapped.
- The API key and bearer token are injected by `APIInterceptor`, not by callers.

## Testing Notes

- Use cases, repositories, and data sources are unit-tested with `mockito`.
- Cubits are tested by asserting emitted state sequences.
- Hive-backed code uses `hive_ce_test`.

---

## PR Checklist

- [ ] Change respects the dependency rule (no inward violations).
- [ ] No networking/Firebase/JSON outside `data/`.
- [ ] New public APIs carry `///` dartdoc (see root `AGENTS.md` §6.1).
- [ ] Strings/routes/colors/assets are centralized, not inlined.
- [ ] `flutter analyze` and `flutter test` pass.

## Architecture Checklist

- [ ] Entities are immutable and JSON-free.
- [ ] DTOs stay in `data/`.
- [ ] Use cases wrap exactly one business action.
- [ ] Repository contract in `domain/`, impl in `data/`.
- [ ] Errors surface as `Failure`/`FailureType`, never raw exceptions.

---

## References

- [02_clean_architecture.md](02_clean_architecture.md)
- [03_feature_architecture.md](03_feature_architecture.md)
- [05_dependency_rule.md](05_dependency_rule.md)
- Root `AGENTS.md`, `rules/AGENTS.md`, `rules/PROJECT_CONTEXT.md`

## Decision Notes

- **DN-01 Freezed → Equatable.** The brief specified Freezed; the codebase uses
  Equatable + hand-written serialization. Documentation and AI rules follow the
  code. Rationale: explicit mappers, no generated model coupling.
- **DN-02 `screens/` → `pages/`.** The presentation layer folder is `pages/`, not
  `screens/`. All docs and generators use `pages/`.
- **DN-03 Firebase scope.** Only `core` + `messaging` are live. Full suite is a
  tracked roadmap item, not current behavior.
- **DN-04 Result pattern.** SaudiGuide expresses "results" via typed failures
  (`Failure`/`FailureType`) + `FailureState`, plus `OperationResult` for
  cancellation — not `Either`/`dartz`. See [15_result_pattern.md](15_result_pattern.md).

---

## Summary

SaudiGuide is a feature-first, Clean Architecture Flutter app. Presentation and
data both depend on domain; domain depends on nothing. Cubit is the default state
tool, use cases are the only entry point into domain logic, repositories are the
only gateway to data sources, and all cross-cutting plumbing lives in `core/`.
Immutable models use Equatable, errors are typed failures, and configuration is
flavor-driven through envied. Every subsequent document elaborates one slice of
this system; all of them obey the dependency rule defined in
[05_dependency_rule.md](05_dependency_rule.md).
