# REFACTOR_GUIDE.md — Refactoring in SaudiGuide

> Change structure without changing behavior. Refactors are separate from features
> and always green. Rules: `.agents/rules/AGENTS.md`. Target patterns: `.agents/docs/`.

---

## Principle

> A refactor preserves observable behavior. If behavior changes, it is a feature or
> a fix — not a refactor — and belongs in a different PR.

Branch: `chore/<slug>` or `refactor/<slug>`. Keep the diff to the refactor only.

---

## Workflow

```
1. PIN BEHAVIOR   → ensure tests cover the current behavior (add them if missing).
2. IDENTIFY SMELL → name the specific problem (wrong layer, duplication, god class…).
3. TARGET SHAPE   → state the destination pattern (cite the .agents/docs/ file).
4. MOVE IN STEPS  → small, compilable increments; run analyze/tests each step.
5. REGEN          → build_runner if DI/models moved.
6. VERIFY         → analyze clean, tests green, behavior unchanged (drive the flow).
7. REPORT         → what moved and why; confirm no behavior change.
```

---

## Common refactors → target shape

### R1. I/O in the wrong layer → push down
Symptom: Dio/Hive in a widget or Cubit.
Target: `Widget → Cubit → UseCase → Repository → DataSource → APIClient`.
Steps: create entity + contract + use case; add model + endpoint + data source +
repo impl; rewire the Cubit to the use case; delete the raw call. (`.agents/docs/05`,`07`.)

### R2. Cubit injects repository → inject use case
Steps: add a `@lazySingleton` use case delegating to the repo; change the Cubit
constructor + DI; update tests. (`.agents/docs/06`,`10`.)

### R3. Model leaks to domain/UI → map at the boundary
Steps: change contract/signatures to entities; add `model.toEntity()` in the repo;
remove model imports from domain/presentation. (`.agents/docs/07`,`09`.)

### R4. Unguarded emit → runLatest
Steps: wrap the use-case call in `runLatest(key, future)`; add
`if (result.isCanceled) return;`; use `requireValue<T>()`. (`.agents/docs/10`,`15`.)

### R5. God class / long method → split
Steps: extract collaborators (mixins like `OperationRunner`, private helpers, sub-
widgets); enforce ≤200/≤30/≤150 line limits. (`.agents/docs/16`.)

### R6. Duplicated logic → extract
Steps: move shared logic to `core/extensions`, a shared component, or a base class;
replace call sites. Promote a widget to `core/components/<kind>` only if 2+ features
use it. (`.agents/docs/04`,`18`.)

### R7. Inline endpoints/URLs → endpoint provider
Steps: create/extend `<Name>Endpoints` (@lazySingleton) returning `APIEndpoint`;
replace inline strings. (`.agents/docs/13`.)

### R8. Hardcoded strings/colors/routes → centralize
Steps: add `LocalizationKeys` + `.tr()`, use theme/`AppColors`, add go_router
extensions; replace literals. (`.agents/docs/16`,`11`,`18`.)

### R9. Stub → real implementation
Symptom: hardcoded data / commented-out use-case call (e.g. `categories`).
Target: uncomment/implement the `runLatest(_useCase(...))` chain; remove
placeholders and `Future.delayed`. (This changes behavior — treat as feature work,
not a pure refactor.) (`.agents/docs/30`.)

### R10. Legacy naming → convention (low priority)
New files pure `snake_case`; fix `UseCase`→`UseCase` in *new* code. Don't mass-rename
legacy files in a feature PR; do it in a dedicated `chore/` PR with care for imports.

---

## Safety rules

- Never refactor without behavior coverage; add characterization tests first.
- One structural change per commit; keep each step compilable.
- Don't mix a refactor with a feature or a fix.
- Don't hand-edit generated files; regenerate.
- Preserve public behavior and error semantics exactly (same `Failure` types, same
  emitted state sequence).

---

## Verification

```bash
dart run build_runner build --delete-conflicting-outputs   # if DI/models moved
dart format .
flutter analyze
flutter test
```
Then drive the affected flow and confirm behavior is identical.

---

## ASCII — refactor loop

```
tests green ─► small structural step ─► analyze+test ─► green? ── no ──► revert step
     ▲                                                    │ yes
     └───────────────── next step ◄──────────────────────┘
done when target shape reached and behavior unchanged
```

---

## Report template

```
Refactor: <what moved> → <target shape> (cite .agents/docs/<n>).
Behavior: unchanged (same states/errors); verified by <tests> + drove <flow>.
Codegen: <regenerated / n-a>. Analyze: clean. Tests: green.
Follow-ups: <any deferred cleanups as separate chore PRs>.
```

---

## Definition of done

Target pattern reached; behavior provably unchanged (tests + driven flow); diff is
refactor-only; analyze + tests green; generated files fresh; reported clearly.
