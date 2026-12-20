# TASK_CHECKLIST.md — Definition of Done

> Run this before declaring any task complete. Every box must be checked or
> explicitly justified. Complements `.agents/rules/REVIEW_CHECKLIST.md` (review lens).

---

## 0. Scope

- [ ] I restated the task and confirmed the feature + layer(s) involved.
- [ ] Ambiguities were clarified before coding (no invented endpoints/packages).
- [ ] The change is one cohesive concern (refactors separated from features).

## 1. Architecture

- [ ] Dependency direction respected: presentation → domain ← data.
- [ ] Domain has no Flutter/Dio/Hive/Firebase/JSON imports.
- [ ] Entities immutable (Equatable, `props`, `copyWith` if needed), no serialization.
- [ ] Models/DTOs stay in `data/`; repositories return **entities**.
- [ ] Repository contract in `domain/`; impl `@LazySingleton(as: Contract)` in `data/`.
- [ ] Use cases single-action, `@lazySingleton`, correct `AsyncUseCase/UseCase` base.
- [ ] No networking/storage/Firebase in widgets or Cubits.

## 2. State & presentation

- [ ] Cubit extends `BaseCubit`, `@injectable`, injects **use cases**.
- [ ] Async calls use `runLatest` with `if (result.isCanceled) return;` before emit.
- [ ] States sealed + Equatable; lifecycle covered (Initial/Loading/Loaded/Empty/Error).
- [ ] Error state implements `FailureState`; page uses `buildErrorListener`.
- [ ] Rebuilds scoped (`BlocSelector`/`const`); widgets ≤150 lines.
- [ ] Cubit provided in the **route builder**, not the page.

## 3. Data & networking

- [ ] Remote data source extends `RemoteDataSource`; uses `fetch`/`getSingle`/`getList`.
- [ ] Non-success throws `ServerException(response.errorMessage)`.
- [ ] Endpoints defined in the feature's `*_endpoint.dart` (no inline URLs / Dio).
- [ ] Local storage via `DiskCacheService`; tokens via `SecureStorageService`.

## 4. Errors

- [ ] Every data-layer `catch` maps via `throw Failure.handle(e)`.
- [ ] No raw exception reaches domain/UI.
- [ ] User-facing messages are localized (`FailureType` keys / `.tr()`).

## 5. Style & naming

- [ ] Classes ≤200, methods ≤30 lines; one responsibility each.
- [ ] `final`/`const` preferred; no `dynamic`; no `print` (use `Log`).
- [ ] Names follow `.agents/docs/17_naming_conventions.md`; new files pure `snake_case`.
- [ ] Public APIs have `///` docs + section banners (root `AGENTS.md` §6.1).
- [ ] No hardcoded strings (localize), colors (theme), or route paths (extensions).

## 6. Security

- [ ] No secrets in source; secrets via `envied`/`AppConfig`.
- [ ] Tokens only in secure storage; no token/PII logging.
- [ ] Credentials injected by `APIInterceptor`, not per call.

## 7. DI & codegen

- [ ] New injectables annotated (scope + `as: Contract`).
- [ ] `dart run build_runner build --delete-conflicting-outputs` run; generated files
      committed, not hand-edited.

## 8. Tests

- [ ] Use cases/repos/data sources unit-tested; Cubit `bloc_test`ed.
- [ ] Error, empty, offline, and cancellation paths covered.
- [ ] `flutter test` passes.

## 9. Verify

- [ ] `dart format .` applied.
- [ ] `flutter analyze` is clean.
- [ ] Behavior exercised end-to-end where it has a runtime surface (drove the flow /
      use case), not only unit tests.

## 10. Report

- [ ] Summary states files changed, why, how verified (commands + result), and any
      Decision Notes.
- [ ] Failures/skips reported honestly (no "done" if tests fail).

---

### Fast gate (must all be true)

```
layers ✔  entities-in/models-hidden ✔  Failure.handle ✔  runLatest+guard ✔
sealed-states ✔  no-hardcoded/secrets ✔  codegen-fresh ✔  analyze ✔  tests ✔
```

If any is false, the task is **not** done.
