# 04 — Folder Structure

> The authoritative map of `lib/`. AI agents must place new files exactly where
> this document dictates. Human reviewers reject PRs that misplace files.

---

## Introduction

A predictable folder structure is a form of documentation: a reader can locate any
file from its responsibility alone. SaudiGuide uses a **feature-first** tree under
`lib/features/` and a shared **infrastructure** tree under `lib/core/`. This
document enumerates every important directory, what belongs in it, and what must
never be placed there.

---

## Theory

Structure encodes architecture. If networking code can only live in
`data/data_sources` and `core/infrastructure/data/network`, then a misplaced Dio
call becomes visible in review purely from its path. The tree is therefore a
guardrail, not decoration.

---

## Architecture — full tree

```
lib/
├── main.dart                     # App bootstrap (init + runApp)
├── app.dart                      # MaterialApp.router, theme, localization
│
├── core/                         # Shared, cross-feature code ONLY
│   ├── core.dart                 # Barrel export (material, router, extensions…)
│   ├── assets/                   # LocalizationKeys, asset path constants
│   ├── common/                   # OperationRunner, DialogGuard, dialog_guard…
│   ├── components/               # Shared widgets, grouped by kind:
│   │   ├── app_bar/ buttons/ container/ date_picker/ dialog/ dropdown/
│   │   ├── icons/ images/ loading/ pages/ popup/ rating/ rows/ scaffold/
│   │   └── scroll/ text_fields/ texts/ views/
│   ├── constants/                # AppConstants, AppColors
│   ├── di/                       # injection.dart + injection.config.dart (generated)
│   ├── env/                      # env.dart (envied), env_data.dart, environment.dart, env.g.dart
│   ├── extensions/               # context/ datetime/ iterable/ numbers/ scroll/
│   │                             #   strings/ text_styles/ theme/
│   ├── infrastructure/           # Base classes + shared data/domain/presentation
│   │   ├── data/
│   │   │   ├── data_sources/remote_datasource.dart
│   │   │   ├── errors/{failure.dart, exceptions.dart}
│   │   │   ├── models/{api_response, typed_api_response, list_api_response,
│   │   │   │           base_model, location_model}.dart
│   │   │   ├── network/{api_client, dio_api_client, api_endpoint,
│   │   │   │           api_interceptor, api_response_parser,
│   │   │   │           dio_module, network_connectivity}.dart
│   │   │   ├── repository/location_repository.dart
│   │   │   └── storage/{storage_service, hive_storage_service,
│   │   │               memory_storage_service, secure_storage_service}.dart
│   │   ├── domain/
│   │   │   ├── entities/{base_entity, enum_key, gender, location,
│   │   │   │            otp_info, pagination_params, pagination_result}.dart
│   │   │   ├── repository/location_repository.dart
│   │   │   └── use_cases/{usecase.dart, get_current_location_usecase.dart}
│   │   └── presentation/
│   │       ├── blocs/base_bloc.dart
│   │       ├── cubits/base_cubit.dart
│   │       └── states/{failure_state.dart, list_paginated_state.dart}
│   ├── router/                   # app_router.dart + *_routes.dart (part files) + router_exports.dart
│   ├── services/                 # firebase/ notification/ parser/ + device, location, permission
│   ├── theme/                    # app_theme.dart (light/dark)
│   └── utils/                    # log.dart, responsive/, validators/
│
└── features/
    └── <feature>/
        ├── data/{data_source(s)/, models/, repository/}
        ├── domain/{entities/, repository/, use_cases/}
        └── presentation/{cubit|bloc/, pages/, widgets/}
```

> The brief listed `core/network`, `core/config`, and `core/services` as siblings.
> In this codebase, **network lives at `core/infrastructure/data/network`**,
> **config lives at `core/env`**, and `core/services` holds device/platform
> services (Firebase, notifications, location). Follow the tree above.

---

## Responsibilities by directory

| Path | Put here | Never put here |
|------|----------|----------------|
| `core/infrastructure/data/network` | HTTP client, interceptor, endpoint base, parser | Feature endpoints (those go in `features/x/data/models`) |
| `core/infrastructure/data/storage` | Storage abstractions + Hive/secure impls | Feature cache keys logic (keep in feature local data source) |
| `core/infrastructure/data/errors` | `Failure`, `FailureType`, exceptions | UI error widgets (those go in `core/components`) |
| `core/infrastructure/domain` | Base entities, base use case, shared contracts | Feature entities |
| `core/infrastructure/presentation` | `BaseCubit`, `BaseBloc`, shared states | Feature Cubits |
| `core/di` | DI init + module registrations | Feature service locators |
| `core/router` | Routes and guards | Feature-internal navigation logic |
| `core/services` | Platform/device/Firebase services | Business rules |
| `core/components` | Reusable widgets | One-off feature widgets |
| `core/env` | Flavor config, secrets access | Hardcoded secrets |
| `features/x/data` | DTOs, endpoints, data sources, repo impl | Entities, widgets |
| `features/x/domain` | Entities, contracts, use cases | Dio/Hive/Flutter |
| `features/x/presentation` | Cubit/Bloc, pages, widgets | Networking, JSON |

---

## Dependency Graph (directory imports)

```
features/*/presentation ─► features/*/domain ◄─ features/*/data
        │                        │                    │
        └───────────► core (infrastructure, di, router, components, services)
domain (feature) ─► core/infrastructure/domain (base_entity, usecase, pagination)
data   (feature) ─► core/infrastructure/data   (network, storage, errors, models)
```

Legal import directions only. A `features/*/domain` file importing
`core/infrastructure/data/network` is a violation.

---

## ASCII Diagram — where a new file goes

```
"I need to..."                              → File location
─────────────────────────────────────────────────────────────────
add a screen                                → features/x/presentation/pages/
add a reusable card for that feature        → features/x/presentation/widgets/
add state orchestration                     → features/x/presentation/cubit/
add a business rule                         → features/x/domain/use_cases/
add a data shape (business)                 → features/x/domain/entities/
add a data contract                         → features/x/domain/repository/
add JSON model                              → features/x/data/models/
add an endpoint                             → features/x/data/models/x_endpoint.dart
add API access                              → features/x/data/data_sources/
add caching access                          → features/x/data/data_sources/ (local)
implement the contract                      → features/x/data/repository/
add a shared button/dialog                  → core/components/
add an app-wide service                     → core/services/
add an env value                            → core/env/ (+ env/.env.*)
add a route                                 → core/router/x_routes.dart (part)
```

---

## Real-world Example

A reviewer sees `import 'package:dio/dio.dart';` inside
`features/home/presentation/pages/home_page.dart`. Because Dio may only appear
under `data/` or `core/infrastructure/data/network`, the path alone proves a
layering violation — the review comment writes itself.

## Code Example — barrel usage

`core/core.dart` is a barrel that re-exports common imports. Feature files import
`../../../../core/core.dart` to avoid long import lists, but must not use barrels
to smuggle cross-layer types.

```dart
import '../../../../core/core.dart'; // material, router, easy_localization, extensions
```

## Best Practices

- Match existing sibling naming when adding files to a folder.
- Keep generated files (`*.config.dart`, `*.g.dart`) untouched by hand.
- Group `core/components` by widget kind, as the tree shows.

## Anti-patterns

- New root-level folders under `lib/` (everything is `core/` or `features/`).
- A `utils/` dumping ground inside features; prefer typed extensions in `core`.
- Feature code in `core/` "temporarily."

## Do / Don't

| Do | Don't |
|----|-------|
| `features/x/presentation/pages/` | `features/x/presentation/screens/` |
| `core/infrastructure/data/network` | `core/network` |
| `core/env` for config | `core/config` |
| Group components by kind | Flat `components/` |

## Bad Example

```
lib/models/user.dart          # ❌ layer-first stray file
lib/services/api.dart         # ❌ not feature/core-scoped
```

## Refactoring Example

Move a widget used by three features from `features/home/presentation/widgets` to
`core/components/<kind>/`, update imports, and delete the original. Do this in a
dedicated PR (no behavior change) per [26_git_workflow.md](26_git_workflow.md).

## Interview Notes

- Structure is a guardrail: the path proves the layer.
- Feature-first localizes ownership and review scope.

## Performance / Security / Testing Notes

- **Performance:** feature isolation supports lazy loading.
- **Security:** secrets confined to `core/env`; tokens to storage impls.
- **Testing:** `test/` mirrors `lib/` (`test/features/x/...`) so tests map 1:1.

## PR Checklist

- [ ] Every new file is under `core/` or `features/x/{data,domain,presentation}`.
- [ ] Naming matches siblings; folders are `snake_case`.
- [ ] No generated file hand-edited.
- [ ] No cross-layer import introduced.

## Architecture Checklist

- [ ] Networking only in `data`/`core/infrastructure/data/network`.
- [ ] Entities only in `domain`; DTOs only in `data`.
- [ ] Shared widgets in `core/components`.

## References

- [03_feature_architecture.md](03_feature_architecture.md) · [05_dependency_rule.md](05_dependency_rule.md) · [17_naming_conventions.md](17_naming_conventions.md)

## Decision Notes

- **DN-04a** Network/config/services placement differs from the brief; the tree
  above is canonical.
- **DN-04b** `test/` mirrors `lib/` for discoverability.

## Summary

`lib/` has exactly two roots: `core/` (shared infrastructure) and `features/`
(vertical slices). Networking is under `core/infrastructure/data/network`, config
under `core/env`, services under `core/services`, and every feature packages its
own `data/`, `domain/`, and `presentation/`. The path of a file is a proof of its
layer; place files accordingly.
