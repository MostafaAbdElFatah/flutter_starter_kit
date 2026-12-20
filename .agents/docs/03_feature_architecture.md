# 03 — Feature Architecture (Feature-First)

> How a single feature is organized, wired, and grown. Complements
> [02_clean_architecture.md](02_clean_architecture.md), which defines the layers;
> this document defines the **feature module** that packages those layers.

---

## Introduction

SaudiGuide is **feature-first**: the top-level unit of organization is a business
capability (`auth`, `categories`, `home`, `offers`, `reels`, `search`,
`favorite`, `notifications`, `settings`, `onboarding`, `items`, `ads`, `lookup`,
`main`), not a technical type. Each feature is a self-contained vertical slice
holding its own `data/`, `domain/`, and `presentation/` layers. Shared plumbing
lives in `core/`.

This maximizes cohesion (everything about a capability is in one folder) and
minimizes coupling (features depend on `core` and, minimally, on other features'
stable contracts).

---

## Theory

Two competing structures exist: **layer-first** (`/data`, `/domain`, `/ui` at the
root, each holding every feature) and **feature-first** (`/features/x/{data,
domain, presentation}`). Layer-first optimizes for "show me all repositories";
feature-first optimizes for "show me everything about auth" — which is what teams
actually do when building and reviewing. SaudiGuide chooses feature-first because
it scales to many features without cross-feature file sprawl and keeps ownership
boundaries obvious.

---

## Architecture

```
features/
└── <feature>/
    ├── data/
    │   ├── data_source(s)/     # remote (extends RemoteDataSource) + local
    │   ├── models/             # DTOs + <feature>_endpoint.dart
    │   └── repository/         # <Feature>RepositoryImpl
    ├── domain/
    │   ├── entities/           # Equatable value objects
    │   ├── repository/         # abstract contract
    │   └── use_cases/          # one action each
    └── presentation/
        ├── cubit/  (or bloc/)  # BaseCubit<State> + sealed State
        ├── pages/              # route targets
        └── widgets/            # feature-scoped widgets
```

> **Folder naming reality check:** some features use `data_source/` (singular,
> `auth`) and others `data_sources/` (plural, `categories`). Prefer the plural
> `data_sources/` for new features to match the shared base file
> (`core/infrastructure/data/data_sources/`), but do not churn existing folders.
> Presentation uses `pages/` (never `screens/`).

---

## Responsibilities (per feature)

| Sub-layer | Responsibility |
|-----------|----------------|
| `presentation/pages` | Route-level widgets; wrap content in `BlocProvider` supplied by the router. |
| `presentation/widgets` | Reusable, feature-scoped UI pieces (cards, tiles, grids). |
| `presentation/cubit` | State orchestration; calls use cases; emits sealed states. |
| `domain/entities` | Business data; immutable; no serialization. |
| `domain/repository` | Contract the presentation/use cases depend on. |
| `domain/use_cases` | Single business actions bound to the repository. |
| `data/models` | DTOs and endpoint providers. |
| `data/data_source(s)` | Remote (API) and local (cache/secure) access. |
| `data/repository` | Contract implementation; DTO↔entity mapping; error wrapping. |

---

## Folder Structure — real example (`categories`)

```
features/categories/
├── data/
│   ├── data_sources/categories_remote_data_source.dart
│   ├── models/categories_endpoint.dart
│   ├── models/category_model.dart          # CategoryModel extends Category
│   └── repository/categories_repository.dart
├── domain/
│   ├── entities/category.dart              # Category extends Equatable
│   ├── repository/categories_repository.dart
│   └── use_cases/get_categories_usecase.dart
└── presentation/
    ├── cubit/categories_cubit.dart         # BaseCubit<CategoriesState>
    ├── cubit/categories_state.dart         # sealed CategoriesState
    ├── pages/categories_list_Page.dart
    ├── pages/sub_categories_list_page.dart
    └── widgets/{categories_grid, category_card, sub_category_tile}.dart
```

---

## Dependency Graph (single feature)

```
                    ┌───────────────────────────┐
                    │  core/ (DI, network, base)│
                    └────────────┬──────────────┘
                                 │ provides
   presentation/cubit ──uses──► domain/use_cases ──uses──► domain/repository (contract)
        │                                                        ▲
        │ rendered by                                            │ implements
   presentation/pages/widgets                          data/repository (impl)
                                                                 │
                                                     data/data_sources ──► APIClient / Storage
                                                                 │
                                                     data/models (DTO) ──► entity mapping
```

Presentation depends on domain use cases only. It must not import
`data/` types.

---

## ASCII Diagram — vertical slice request flow

```
[categories_list_Page] --context.read<CategoriesCubit>().loadCategories()-->
[CategoriesCubit] emit(CategoriesLoading)
      | _getCategoriesUseCase(NoParams()) via runLatest(CategoriesOperation.loadCategories)
      v
[GetCategoriesUseCase] --> repository.getCategories()
      v
[CategoriesRepositoryImpl] --> remote.getCategories() ; map CategoryModel -> Category
      v
[CategoriesRemoteDataSource] --> getList<CategoryModel>(endpoint, CategoryModel.fromJson)
      v
[APIClient/Dio] --> API
      ^
      | success: emit(CategoriesLoaded(categories)) | failure: emit(CategoriesError(...))
[categories_grid] rebuilds
```

---

## Real-world Example

Adding a **"Store Details"** capability:

1. Create `features/store_details/` with the three layers.
2. `domain/entities/store.dart` — `Store extends Equatable`.
3. `domain/repository/store_repository.dart` — `abstract class StoreRepository`.
4. `domain/use_cases/get_store_usecase.dart` — `AsyncUseCase<StoreRepository, Store, StoreId>`.
5. `data/models/store_model.dart` — `StoreModel` with `fromJson`/`toEntity`.
6. `data/models/store_endpoint.dart` — `StoreEndpoints` returning `APIEndpoint`.
7. `data/data_sources/store_remote_data_source.dart` — extends `RemoteDataSource`.
8. `data/repository/store_repository.dart` — `@LazySingleton(as: StoreRepository)`.
9. `presentation/cubit/store_cubit.dart` + `store_state.dart` — sealed states.
10. `presentation/pages/store_details_page.dart`.
11. Register a route in `core/router` (`store_routes.dart` as `part`).
12. Run `dart run build_runner build` to regenerate DI.

---

## Code Example — feature Cubit + sealed state (from `categories`)

```dart
@injectable
class CategoriesCubit extends BaseCubit<CategoriesState> {
  final GetCategoriesUseCase _getCategoriesUseCase;
  CategoriesCubit({required GetCategoriesUseCase getCategoriesUseCase})
      : _getCategoriesUseCase = getCategoriesUseCase,
        super(const CategoriesInitial());

  static CategoriesCubit of(BuildContext context, {bool listen = false}) =>
      BaseCubit.of(context, listen: listen);

  Future<void> loadCategories() async {
    emit(const CategoriesLoading());
    try {
      final result = await runLatest<List<Category>>(
        CategoriesOperation.loadCategories,
        _getCategoriesUseCase(const NoParams()),
      );
      if (result.isCanceled) return;
      emit(CategoriesLoaded(categories: result.requireValue<List<Category>>()));
    } catch (error) {
      emit(CategoriesError(errorMessage: error.toString()));
    }
  }
}
```

```dart
sealed class CategoriesState extends Equatable {
  const CategoriesState();
}
final class CategoriesInitial extends CategoriesState { const CategoriesInitial(); @override List<Object?> get props => const []; }
final class CategoriesLoading extends CategoriesState { const CategoriesLoading(); @override List<Object?> get props => const []; }
final class CategoriesLoaded extends CategoriesState {
  final List<Category> categories;
  const CategoriesLoaded({required this.categories});
  bool get isEmpty => categories.isEmpty;
  @override List<Object?> get props => [categories];
}
final class CategoriesError extends CategoriesState implements FailureState {
  @override final String errorMessage;
  const CategoriesError({required this.errorMessage});
  @override List<Object?> get props => [errorMessage];
}
```

---

## Best Practices

- Keep a feature's public surface small; other features should depend only on its
  **domain contracts**, never its Cubit or data classes.
- Co-locate feature widgets in `presentation/widgets`; promote to
  `core/components` only when genuinely cross-feature.
- Name the error state to implement `FailureState` so shared listeners work.
- Provide a `static of(context)` on the Cubit for ergonomic access.

## Anti-patterns

- A feature importing another feature's `data/` layer.
- Business logic in `pages/`.
- Duplicated endpoint strings across features (centralize in the feature's
  `*_endpoint.dart`).
- Mixing two capabilities in one feature folder.

## Do / Don't

| Do | Don't |
|----|-------|
| `features/offers/...` self-contained | Scatter offers code across `/ui`, `/data` roots |
| Depend on `domain/repository` contract | Depend on another feature's Cubit |
| `presentation/pages` route targets | `presentation/screens` |
| Promote to `core` when 2+ features share | Premature generalization |

## Bad Example

```dart
// ❌ categories page reaching into auth data layer
import '../../../auth/data/data_source/auth_local_data_source.dart';
```

## Refactoring Example

Cross-feature need discovered (both `home` and `search` need "recent stores"):
extract a `recent_stores` capability or a `core` service exposing a domain
contract, then have both features depend on the contract — not on each other.

## Interview Notes

- Feature-first + Clean Architecture = high cohesion, low coupling, testable
  slices.
- The dependency rule still applies *inside* each feature.

## Performance Notes

Feature isolation enables lazy route/feature loading and keeps rebuild scopes
local to a feature's widget subtree.

## Security Notes

Sensitive flows (auth, delete account) keep their data access inside the feature's
data layer; tokens never surface in presentation.

## Testing Notes

Each feature is independently testable: mock its repository to test the Cubit;
mock its data sources to test the repository impl.

## PR Checklist

- [ ] New feature has all three layers with correct folder names.
- [ ] No cross-feature `data/`/`presentation/` imports.
- [ ] Error state implements `FailureState`.
- [ ] Route registered in `core/router`.
- [ ] `build_runner` re-run; DI compiles.

## Architecture Checklist

- [ ] Domain contract exists before data impl.
- [ ] Use cases single-action.
- [ ] DTOs and endpoints in `data/`.
- [ ] Cubit provided via router `BlocProvider`.

## References

- [02_clean_architecture.md](02_clean_architecture.md) · [04_folder_structure.md](04_folder_structure.md) · [28_feature_checklist.md](28_feature_checklist.md)

## Decision Notes

- **DN-03a `data_source/` vs `data_sources/`.** Both exist historically. New code
  uses plural. No mass rename.
- **DN-03b Cubit default.** Features default to Cubit; use Bloc only when event
  transformers (debounce/throttle) are needed (e.g. `search`).

## Summary

A feature is a vertical slice with its own data/domain/presentation layers,
depending only on `core` and other features' stable domain contracts. Presentation
drives use cases; data implements domain contracts; DTOs and endpoints stay in
data. Mirror the `auth` and `categories` features for structure, naming, and
state design.
