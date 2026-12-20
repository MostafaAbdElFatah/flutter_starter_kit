# 17 — Naming Conventions

> Exact naming rules for types, members, files, folders, routes, states, use
> cases, and DI. Naming is an interface; consistency here is what lets both humans
> and AI agents find and predict code.

---

## Introduction

Names are the primary index into a codebase. SaudiGuide uses Dart's standard casing
plus project-specific patterns for use cases, Cubits, states, endpoints, and
routes. This document is the definitive reference; when adding code, match these
patterns exactly.

---

## Theory

Predictable names reduce search cost to zero: from a feature name and a role you can
derive the file and class name (`categories` + "the state orchestrator" →
`CategoriesCubit` in `categories_cubit.dart`). Deviations force readers to grep.

---

## Casing rules

| Element | Case | Example |
|---------|------|---------|
| Class, enum, typedef, extension, mixin | `PascalCase` | `AuthCubit`, `FailureType`, `OperationRunner` |
| Variable, parameter, property, method, function | `camelCase` | `loadCategories`, `errorMessage` |
| File, folder | `snake_case` | `auth_cubit.dart`, `use_cases/` |
| Constant | `camelCase` (`static const`) | `AuthRoutes.login` |
| Enum value | `camelCase` | `HttpMethod.get`, `AuthOperation.login` |
| Type parameter | single upper letter or `PascalCase` | `R`, `T`, `P`, `Model` |

> Note: one existing file is `categories_list_Page.dart` (mixed case). New files
> must be pure `snake_case` (`categories_list_page.dart`); do not replicate the
> legacy casing.

---

## Domain naming

| Role | Pattern | Example |
|------|---------|---------|
| Entity | `Noun` | `User`, `Category`, `Store` |
| Value-object input | `NounCredentials`/`NounParams` | `LoginCredentials`, `SearchParams` |
| Repository contract | `NounRepository` | `AuthRepository` |
| Use case | `VerbNounUseCase` | `LoginUseCase`, `GetCategoriesUseCase`, `DeleteAccountUseCase` |
| No-params marker | `NoParams` | `_useCase(const NoParams())` |

> `GetCategoriesUseCase` uses lowercase `case`; prefer `UseCase` (PascalCase) for
> new code. Keep existing names stable.

---

## Data naming

| Role | Pattern | Example |
|------|---------|---------|
| DTO/model | `NounModel` | `UserModel`, `CategoryModel`, `LoginUserModel` |
| Endpoint provider | `NounEndpoints` | `AuthEndpoints` |
| Remote data source | `NounRemoteDataSource` (+ `Impl`) | `AuthRemoteDataSource`, `AuthRemoteDataSourceImpl` |
| Local data source | `NounLocalDataSource` (+ `Impl`) | `AuthLocalDataSource`, `AuthLocalDataSourceImpl` |
| Repository impl | `NounRepositoryImpl` | `AuthRepositoryImpl` |

---

## Presentation naming

| Role | Pattern | Example |
|------|---------|---------|
| Cubit | `NounCubit` | `AuthCubit`, `CategoriesCubit` |
| Bloc | `NounBloc` | `SearchBloc` |
| State (sealed base) | `NounState` | `AuthState`, `CategoriesState` |
| State variants | `NounVerb`/adjective | `AuthLoading`, `CategoriesLoaded`, `AuthAuthenticated`, `CategoriesError` |
| Operation key enum | `NounOperation` | `AuthOperation.login`, `CategoriesOperation.loadCategories` |
| Page | `NounPage` | `LoginPage`, `CategoriesListPage` |
| Widget | descriptive noun | `CategoryCard`, `CategoriesGrid`, `SubCategoryTile` |

State variant conventions: `Initial`, `Loading`, `Loaded`, `Empty` (or `isEmpty`
getter), `Error` (implements `FailureState`), and domain-specific variants
(`AuthAuthenticated`, `AuthUnauthenticated`).

---

## Routing naming

| Role | Pattern | Example |
|------|---------|---------|
| Path constants class | `NounRoutes` | `AuthRoutes`, `HomeRoutes` |
| Path constant | `camelCase` | `AuthRoutes.login = '/login'` |
| Router list class | `NounRouter` | `AuthRouter.routes` |
| Navigation extension | `GoRouterNounRoutesExtension` | `goToLogin()`, `pushRegister()` |

---

## Booleans & getters

Booleans read as questions: `isLoading`, `isSuccess`, `isVerified`, `hasUser`,
`hasMore`, `isCanceled`, `isEmpty`. Getters describe the value, not the computation:
`errorMessage`, `nextPage`, `requireData`.

---

## DI naming

- Bind impls to contracts: `@LazySingleton(as: AuthRepository)`.
- Global accessors: `appConfig`, `appLocaleState`, `dialogGuard`, `get<T>()`.

---

## Dependency Graph (name derivation)

```
feature "offers"
 ├─ domain: Offer, OffersRepository, GetOffersUseCase
 ├─ data:   OfferModel, OffersEndpoints, OffersRemoteDataSource(Impl), OffersRepositoryImpl
 └─ present: OffersCubit, OffersState(+variants), OffersOperation, OffersPage, OfferCard
```

## ASCII Diagram — from feature name to files

```
"categories" →
  categories/domain/entities/category.dart            → class Category
  categories/domain/repository/categories_repository.dart → abstract CategoriesRepository
  categories/domain/use_cases/get_categories_usecase.dart → GetCategoriesUseCase
  categories/data/models/category_model.dart          → class CategoryModel
  categories/data/models/categories_endpoint.dart     → class CategoriesEndpoints
  categories/presentation/cubit/categories_cubit.dart → class CategoriesCubit
  categories/presentation/pages/categories_list_page.dart → CategoriesListPage
```

## Real-world Example

From `CategoriesError implements FailureState` with `errorMessage`, a reviewer knows
instantly: it's the error variant of `CategoriesState`, it renders via
`buildErrorListener`, and it carries a localized message — all from naming.

## Best Practices

- Derive names mechanically from feature + role.
- Keep abbreviations out (`GetProfileUseCase`, not `GetProfUC`).
- Name enums of operation keys `NounOperation`.
- Match sibling file naming exactly.

## Anti-patterns

- `Manager`, `Helper`, `Util` grab-bag classes.
- Mixed-case file names for new files.
- Inconsistent `UseCase`/`Usecase` casing in new code.
- Boolean named as a noun (`loading` instead of `isLoading`).

## Do / Don't

| Do | Don't |
|----|-------|
| `LoginUseCase` | `AuthHelper` |
| `is_logged_in_usecase.dart` | `IsLoggedInUseCase.dart` |
| `CategoriesError` | `CatErrState` |
| `AuthRoutes.login` | `'/login'` literal at call site |

## Bad Example

```dart
class AuthMgr { void doAuth(dynamic p) {} } // ❌ vague name, vague method, dynamic
```

## Refactoring Example

Rename `AuthMgr.doAuth` → `AuthCubit.login`, split responsibilities, and move the
network action to `LoginUseCase`.

## Interview Notes

- Naming is an index: role + feature ⇒ file + class.
- Sealed state variants encode the UI lifecycle in their names.

## Performance / Security / Testing Notes

- **Performance:** n/a (naming), but predictable names speed navigation and review.
- **Security:** never name-leak secrets (`apiKeyProd`) into logs.
- **Testing:** test files mirror source names (`auth_cubit_test.dart`).

## PR Checklist

- [ ] New files pure `snake_case`.
- [ ] Types PascalCase, members camelCase.
- [ ] Use case/state/endpoint/route names follow the patterns.
- [ ] Booleans are predicates.

## Architecture Checklist

- [ ] Contract vs impl names distinguished (`X` vs `XImpl`, `as: X`).
- [ ] Operation key enums present for `runLatest`.

## References

- [16_coding_style.md](16_coding_style.md) · [04_folder_structure.md](04_folder_structure.md) · Root `AGENTS.md` §6

## Decision Notes

- **DN-17** Legacy names (`categories_list_Page.dart`, `GetCategoriesUseCase`) are
  kept for stability; new code uses the corrected conventions.

## Summary

Types are PascalCase, members camelCase, files/folders snake_case. Use cases are
`VerbNounUseCase`, states are `NounState` with lifecycle variants, models are
`NounModel`, endpoints `NounEndpoints`, routes `NounRoutes`/`NounRouter`. Names are
derived mechanically from feature + role so any file is predictable from its
purpose.
