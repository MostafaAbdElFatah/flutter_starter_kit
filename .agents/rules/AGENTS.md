---
trigger: always_on
---

# AGENTS.md — AI Rules for SaudiGuide (`.ai`)

> Canonical operating rules for AI coding agents (Claude Code, Codex, Cursor,
> Copilot) working in this repository. This file is authoritative. The detailed
> rationale lives in `.agents/docs/`. If this file and a `.agents/docs/` example ever disagree,
> **this file wins** — and the doc is corrected.
>
> Relationship to the **root** `AGENTS.md`: the root file is the top-level project
> rule set. This `.agents/rules/AGENTS.md` is aligned with it and adds AI-workflow specifics.
> If they diverge, follow the root `AGENTS.md`, then reconcile.

---

## 0. Before writing any code, read

- `.agents/docs/05_dependency_rule.md` — the one invariant.
- `.agents/docs/02_clean_architecture.md` — layers and artifacts.
- `.agents/docs/16_coding_style.md` + `.agents/docs/17_naming_conventions.md` — style/naming.
- `.agents/docs/10_bloc_guidelines.md` — Cubit/Bloc + `runLatest`.
- `.agents/docs/14_error_handling.md` — `Failure`/`FailureType`.
- `.agents/rules/PROJECT_CONTEXT.md` — the stack as it actually is.

Follow all rules in those documents. Never violate Clean Architecture. Always
explain any architectural decision before changing existing structure.

---

## 1. Hard rules (never break)

- Dependency direction: **presentation → domain ← data**. Domain depends on nothing
  outward.
- No networking (Dio), storage (Hive), or Firebase in widgets or Cubits/Blocs.
- No JSON in entities. `Model.fromJson`, never `Entity.fromJson`.
- Models/DTOs never leave `data/`. Repositories return **entities**.
- Cubits inject **use cases**, never repositories or data sources.
- All data-layer errors map through `Failure.handle`; raw exceptions never reach
  domain/UI.
- Async use-case calls in Cubits go through `runLatest` with an `isCanceled` guard.
- No hardcoded user-facing strings (use `LocalizationKeys.*.tr()`), colors (use
  theme), or route paths (use go_router extensions).
- Secrets via `envied`/`AppConfig`; tokens via `SecureStorageService` only. Never
  log tokens/PII.
- Never hand-edit generated files (`injection.config.dart`, `*.g.dart`, `env.g.dart`).
- **Fully document every line you write.** Public classes, widgets, use cases,
  repository contracts, Cubits/Blocs, and data sources carry a `///` dartdoc block
  (summary, purpose paragraph, documented params, `/// Example usage:`); non-obvious
  logic and private helpers carry a `//` explaining intent. Add docs as you write,
  not after (see `.agents/docs/16_coding_style.md` §Documentation).
- **Widget files stay small: ≤ 150 lines.** When a `build` or file grows past that,
  extract sub-widgets; no 300-line `build` methods (see `.agents/docs/18_widget_guidelines.md`).
- **Reused widgets get their own file.** If a widget is used more than once within a
  feature, do not inline-duplicate it — extract it into its own file under
  `features/x/presentation/widgets/` (cross-feature/shared widgets go in `core/components/`).

---

## 2. The canonical shapes (copy these)

**Entity** (domain, immutable, Equatable, no JSON):
```dart
class X extends Equatable { const X({required this.id}); final String id; @override List<Object?> get props => [id]; }
```

**Use case** (one action, `@lazySingleton`):
```dart
@lazySingleton
class DoXUseCase extends AsyncUseCase<XRepository, Result, Params> {
  DoXUseCase(super.repository);
  @override Future<Result> call(Params p) => repository.doX(p);
}
```

**Repository contract** (domain) + **impl** (data):
```dart
abstract class XRepository { Future<X> getX(); }

@LazySingleton(as: XRepository)
class XRepositoryImpl implements XRepository {
  @override Future<X> getX() async { try { return (await _remote.getX()).toEntity(); } catch (e) { throw Failure.handle(e); } }
}
```

**Remote data source** (extends base):
```dart
@LazySingleton(as: XRemoteDataSource)
class XRemoteDataSourceImpl extends RemoteDataSource implements XRemoteDataSource {
  Future<XModel> getX() async {
    final r = await getSingle<XModel>(target: _endpoints.getX(), mapper: XModel.fromJson);
    if (r.isSuccess) return r.requireData;
    throw ServerException(r.errorMessage);
  }
}
```

**Cubit + sealed state**:
```dart
@injectable
class XCubit extends BaseCubit<XState> {
  XCubit({required GetXUseCase getX}) : _getX = getX, super(const XInitial());
  static XCubit of(BuildContext c, {bool listen = false}) => BaseCubit.of(c, listen: listen);
  Future<void> load() async {
    emit(const XLoading());
    try {
      final r = await runLatest<X>(XOperation.load, _getX(const NoParams()));
      if (r.isCanceled) return;
      emit(XLoaded(r.requireValue<X>()));
    } catch (e) { emit(XError(errorMessage: e.toString())); }
  }
}

sealed class XState extends Equatable { const XState(); }
final class XError extends XState implements FailureState { @override final String errorMessage; const XError({required this.errorMessage}); @override List<Object?> get props => [errorMessage]; }
```

**Route** (`part` file): `XRoutes` (paths) + `XRouter.routes` (BlocProvider builders)
+ `GoRouterXExtension`, registered in `AppRouter.routes`.

---

## 3. Stack facts (do not assume otherwise)

- Immutable models use **`equatable` + hand-written / `json_serializable`
  serialization**. **No Freezed.**
- Presentation folder is **`pages/`**, not `screens/`.
- Error handling is **typed exceptions** (`Failure`/`FailureType`) + `FailureState`,
  plus `OperationResult` for cancellation. **No `Either`/`dartz`.**
- Firebase = `firebase_core` + `firebase_messaging` only (Crashlytics/Analytics/
  Remote Config/Auth are roadmap — do not import unless asked).
- Networking lives in `core/infrastructure/data/network`; config in `core/env`.
- DI: `get_it` + `injectable`; `@injectable` for Cubits, `@lazySingleton` /
  `@LazySingleton(as: …)` elsewhere.

Full detail: `.agents/rules/PROJECT_CONTEXT.md`.

---

## 4. Behavior

- Reuse existing base classes, components, mappers, and utilities before adding new
  ones.
- Do not invent endpoints, models, states, or dependencies not required by the task.
- Keep diffs small, cohesive, and reviewable; one concern per change.
- If requirements are ambiguous or incomplete, ask before coding.
- After changing DI/models/env, run `dart run build_runner build --delete-conflicting-outputs`.
- Before finishing: `flutter analyze` and `flutter test` must pass; `dart format`
  applied.
- Match the surrounding code's comment density, naming, and idioms; document public
  APIs per root `AGENTS.md` §6.1.

---

## 5. Definition of done

- [ ] Respects the Dependency Rule; correct layer ownership.
- [ ] Entities immutable/JSON-free; models in `data/`; repos return entities.
- [ ] Cubit injects use cases; async via `runLatest` + guard; states sealed; error
      implements `FailureState`.
- [ ] Errors via `Failure.handle`; no raw exceptions escape.
- [ ] No hardcoded strings/colors/routes; no secrets/tokens misplaced or logged.
- [ ] Codegen regenerated; `flutter analyze` + `flutter test` green.
- [ ] Tests added/updated for changed behavior.

---

## 6. Build & test commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format .
flutter analyze
flutter test
```

---

## 7. Quick "wrong → correct"

```
UI → Dio                         →  UI → Cubit → UseCase → Repository → DataSource
Entity.fromJson()                →  Model.fromJson() → toEntity()
Cubit(repository)                →  Cubit(useCase)
emit after await                 →  runLatest + if (isCanceled) return
Hive.put('token', t)             →  SecureStorageService.saveToken(t)
Text('Login')                    →  Text(LocalizationKeys.login.tr())
Navigator.pushNamed('/login')    →  context.goToLogin()
```

See `.agents/docs/30_common_mistakes.md` for the full catalog.
