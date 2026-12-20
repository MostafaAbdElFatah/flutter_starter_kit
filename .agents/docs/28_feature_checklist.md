# 28 — Feature Creation Checklist

> The step-by-step procedure to add a new feature correctly, from domain contract
> to registered route. Pair with [rules/FEATURE_TEMPLATE.md](../rules/FEATURE_TEMPLATE.md)
> for copy-paste scaffolding.

---

## Introduction

Every feature follows the same construction order so it lands consistent with the
architecture the first time. This checklist encodes that order and the acceptance
criteria. AI agents implementing a feature must follow it end to end and stop for
clarification if requirements are ambiguous.

---

## Theory

Building inside-out (domain first, presentation last) guarantees the Dependency
Rule holds at every step: you cannot accidentally depend on a data type from the
domain because the data layer doesn't exist yet when you write the domain.

---

## Construction order

```
1. domain/entities        (Equatable, immutable, no JSON)
2. domain/repository       (abstract contract, entity-typed)
3. domain/use_cases        (one action each, AsyncUseCase/UseCase, @lazySingleton)
4. data/models             (DTOs: fromJson/toJson/fromEntity/toEntity)
5. data/models/<x>_endpoint(APIEndpoint providers, @lazySingleton)
6. data/data_sources       (remote extends RemoteDataSource; local via storage)
7. data/repository          (impl @LazySingleton(as: Contract); map + Failure.handle)
8. presentation/cubit       (BaseCubit<State> + sealed State; runLatest)
9. presentation/pages       (route target)
10. presentation/widgets    (feature-scoped, const, ≤150 lines)
11. core/router/<x>_routes  (part file: Routes + Router + extension)
12. build_runner            (regenerate DI/serialization)
13. tests                   (use cases, repo, data source, cubit; error/empty/cancel)
14. localization            (add keys; no hardcoded strings)
```

---

## Step-by-step with acceptance criteria

### 1. Entities
- [ ] `X extends Equatable`, `const` constructor, `props`, `copyWith` if needed.
- [ ] No serialization, no I/O.

### 2. Repository contract
- [ ] `abstract class XRepository` in `domain/repository`.
- [ ] Entity/primitive signatures only; throws `Failure`.

### 3. Use cases
- [ ] One action per class; `AsyncUseCase<XRepository, T, P>` (or sync).
- [ ] `@lazySingleton`; `NoParams` when parameter-less.

### 4. Models (DTOs)
- [ ] In `data/models`; `fromJson`/`toJson`; `toEntity`/`fromEntity`.
- [ ] No entity carries JSON.

### 5. Endpoints
- [ ] `@lazySingleton class XEndpoints` returning `APIEndpoint` (versioned via
      `endpoint:` or `.custom`/`.fullUrl`).
- [ ] No inline URLs in data sources.

### 6. Data sources
- [ ] Remote extends `RemoteDataSource`; uses `fetch`/`getSingle`/`getList`.
- [ ] Non-success → `ServerException(response.errorMessage)`.
- [ ] Local uses `DiskCacheService`/`SecureStorageService`; keys as `static const`.

### 7. Repository impl
- [ ] `@LazySingleton(as: XRepository)`.
- [ ] Maps DTO→entity; every `catch` → `throw Failure.handle(e)`.
- [ ] Owns caching/session policy.

### 8. Cubit + state
- [ ] `@injectable class XCubit extends BaseCubit<XState>`.
- [ ] Sealed `XState` with Initial/Loading/Loaded/(Empty)/Error; Error implements
      `FailureState`.
- [ ] `static of(context)`; async via `runLatest` + `isCanceled` guard.

### 9. Pages
- [ ] `XPage` in `presentation/pages`; provided a Cubit by the router.
- [ ] `buildErrorListener` installed; navigation via go_router extensions.

### 10. Widgets
- [ ] `const`, ≤150 lines, theme + localization only; documented per §6.1.

### 11. Route
- [ ] `x_routes.dart` `part of app_router.dart`: `XRoutes` (paths), `XRouter.routes`
      (BlocProvider-wrapped builders), `GoRouterXExtension`.
- [ ] Registered in `AppRouter.routes`.

### 12. Codegen
- [ ] `dart run build_runner build --delete-conflicting-outputs`; DI compiles.

### 13. Tests
- [ ] Unit tests for use cases/repo/data source; `bloc_test` for Cubit.
- [ ] Error, empty, offline, cancellation covered.

### 14. Localization
- [ ] Keys added to `LocalizationKeys` and translation files; `.tr()` used.

---

## Dependency Graph (build order matches import direction)

```
1 entities ◄─ 2 contract ◄─ 3 use cases          (domain, no outward deps)
   ▲            ▲
   │            │ implemented by
4 models → 5 endpoints → 6 data sources → 7 repo impl   (data → domain)
                                              ▲
8 cubit → 9 pages → 10 widgets ───────────────┘         (presentation → domain)
11 route → 12 codegen → 13 tests → 14 l10n
```

## ASCII Diagram — done criteria

```
[domain compiles without data] ✔
[data implements every contract method] ✔
[cubit emits Initial→Loading→Loaded/Error] ✔
[route reachable + guarded if needed] ✔
[build_runner clean, analyze clean, tests green] ✔
```

## Real-world Example

Reproduce the `auth` feature's shape for any CRUD-style capability: it already
demonstrates all 14 steps (entities, credentials, contract, seven use cases, models,
endpoints, remote+local data sources, repo impl, Cubit+sealed state, pages, route).

## Best Practices

- Build inside-out; never start from the widget.
- Reuse base classes and components before creating new ones.
- Keep the feature's public surface to its domain contracts.
- Add tests and localization in the same PR.

## Anti-patterns

- Starting with the UI and back-filling the domain.
- Skipping the contract and calling data sources from the Cubit.
- Forgetting `build_runner` (DI won't resolve).
- Hardcoding strings/URLs/routes.

## Do / Don't

| Do | Don't |
|----|-------|
| Domain first | UI first |
| `@LazySingleton(as: Contract)` | Register impl type only |
| `runLatest` in Cubit | Unguarded emit |
| Route as `part` file | Inline `Navigator` |

## Bad Example

A feature with only `presentation/` and a Cubit calling `Dio()` directly — no
domain, no contract, no data layer. Reject and rebuild per the checklist.

## Refactoring Example

Given a UI-only prototype, extract entities + contract + use case, move I/O into a
data source + repo impl, and rewire the Cubit to the use case.

## Interview Notes

- Inside-out construction structurally enforces the Dependency Rule.
- The checklist is the definition of "feature done."

## Performance / Security / Testing Notes

- **Performance:** paginate lists; scope rebuilds; cache images (21).
- **Security:** tokens secure, no secrets, credentials via interceptor (22).
- **Testing:** cover error/empty/cancellation, not just happy path (20).

## PR Checklist

- [ ] All 14 steps complete with acceptance criteria met.
- [ ] `build_runner` fresh; analyze + tests green.
- [ ] No boundary violations; no hardcoded strings/URLs.
- [ ] Route registered; error listener installed.

## Architecture Checklist

- [ ] Domain has no outward deps.
- [ ] Contracts precede impls.
- [ ] Cubit injects use cases; states sealed.

## References

- [03_feature_architecture.md](03_feature_architecture.md) · [rules/FEATURE_TEMPLATE.md](../rules/FEATURE_TEMPLATE.md) · [06_domain_layer.md](06_domain_layer.md) · [07_data_layer.md](07_data_layer.md) · [08_presentation_layer.md](08_presentation_layer.md)

## Decision Notes

- **DN-28** The canonical build order is domain → data → presentation → route →
  codegen → tests → l10n; `auth` is the reference implementation.

## Summary

Add features inside-out: entities, contract, use cases, then models, endpoints, data
sources, repository impl, then Cubit + sealed state, pages, widgets, and finally the
route; regenerate DI, add tests and localization. Meet the acceptance criteria at
each step and mirror the `auth` feature.
