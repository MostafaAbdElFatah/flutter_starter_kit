# REVIEW_CHECKLIST.md — Review Lens for SaudiGuide

> Use this to review a diff (human or AI). Ordered by priority: architecture first,
> style last. Cite the referenced doc for each blocking finding. Full guidance:
> `.agents/docs/27_code_review.md`.

---

## How to use

- Go top to bottom. **Blocking** items must be fixed before approval.
- For each blocking finding, name the file:line, the rule, and the fix.
- Report findings most-severe first. Defer pure style to `dart format`/lints.

---

## 1. Architecture & boundaries — BLOCKING (`.agents/docs/05`, `.agents/docs/02`)

- [ ] Dependency direction correct (presentation → domain ← data); no inward
      violation.
- [ ] No `dio`/`hive`/`firebase` import in `domain/` or `presentation/`.
- [ ] Entities immutable + JSON-free; DTOs confined to `data/`.
- [ ] Repository contract in `domain/`; impl `@LazySingleton(as: …)` in `data/`.
- [ ] Cubit injects use cases, not repositories/data sources.
- [ ] Reuses existing base classes/components instead of duplicating.

## 2. Correctness & error handling — BLOCKING (`.agents/docs/14`, `.agents/docs/07`)

- [ ] All data-layer `catch` blocks map via `Failure.handle`.
- [ ] Data sources throw `ServerException` on non-success; offline handled by base.
- [ ] No raw exception escapes to domain/UI.
- [ ] Edge cases handled: empty, error, offline, cancellation.

## 3. State & concurrency — BLOCKING (`.agents/docs/10`, `.agents/docs/15`, `.agents/docs/19`)

- [ ] States sealed, immutable, Equatable; error implements `FailureState`.
- [ ] Async via `runLatest` with `isCanceled` guard before emit.
- [ ] Rebuild scope narrowed (`BlocSelector`) where relevant.
- [ ] Cubit `@injectable`; provided in route builder.

## 4. Security — BLOCKING (`.agents/docs/22`)

- [ ] No secrets in source; secrets via `envied`/`AppConfig`.
- [ ] Tokens only in secure storage; no token/PII in logs, state, analytics, or
      route params.
- [ ] Credentials injected by interceptor, not per call.

## 5. Tests — BLOCKING if behavior changed (`.agents/docs/20`)

- [ ] Use cases/repos/data sources unit-tested; Cubit `bloc_test`ed.
- [ ] Error/empty/cancellation covered; tests assert behavior, not internals.
- [ ] `flutter test` passes.

## 6. Naming & docs — SHOULD-FIX (`.agents/docs/16`, `.agents/docs/17`)

- [ ] Names follow conventions; new files pure `snake_case`.
- [ ] Public APIs have `///` docs + section banners (root `AGENTS.md` §6.1).
- [ ] No hardcoded strings/colors/routes.

## 7. Codegen & hygiene — SHOULD-FIX (`.agents/docs/12`, `.agents/docs/26`)

- [ ] `build_runner` re-run; generated files fresh and not hand-edited.
- [ ] One concern per PR; refactors separated from features.
- [ ] `dart format` applied; `flutter analyze` clean.

## 8. Style & nits — NON-BLOCKING

- [ ] Minor readability suggestions (`nit:` prefix); defer to formatter/lints.

---

## Common blocking findings → citation

| Finding | Cite |
|---|---|
| UI/Cubit calls Dio/Hive/Firebase | `.agents/docs/05`, `.agents/docs/13`, `.agents/docs/23` |
| `Entity.fromJson` / model in domain | `.agents/docs/06`, `.agents/docs/07` |
| Cubit injects repository | `.agents/docs/05`, `.agents/docs/06` |
| Raw exception to UI | `.agents/docs/14` |
| Emit after await, no guard | `.agents/docs/10`, `.agents/docs/15` |
| Hardcoded string/color/route | `.agents/docs/16`, `.agents/docs/18`, `.agents/docs/11` |
| Token in Hive / secret in source | `.agents/docs/22`, `.agents/docs/24` |
| Hand-edited generated file | `.agents/docs/12`, `.agents/docs/26` |

---

## Reviewer decision

```
Any BLOCKING unchecked?  ── yes ──► Request changes (cite doc + fix)
        │ no
Behavior changed without tests? ── yes ──► Request changes (.agents/docs/20)
        │ no
SHOULD-FIX items?  ── note them (non-blocking if minor)
        │
Approve
```

---

## For AI reviewers

- Verify each blocking finding is real (trace the code path); do not report style as
  blocking.
- Output most-severe first with file:line, the violated rule, a one-line failure
  scenario, and the concrete fix.
- If the diff is clean, say so plainly.
