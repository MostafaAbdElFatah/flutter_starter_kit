# BUGFIX_WORKFLOW.md — Fixing Bugs in SaudiGuide

> The disciplined path from symptom to verified fix. Fix causes in the owning
> layer, not symptoms in the UI. Rules: `.agents/rules/AGENTS.md`. Mistakes catalog:
> `.agents/docs/30_common_mistakes.md`.

---

## The workflow

```
1. REPRODUCE   → get a reliable repro (steps, inputs, env/flavor).
2. LOCATE      → find the owning layer (presentation? domain? data? core?).
3. ROOT CAUSE  → explain WHY it happens, not just where.
4. TEST FIRST  → write a failing test that captures the bug.
5. FIX MINIMAL → smallest change in the owning layer; no drive-by rewrites.
6. VERIFY      → test passes; analyze clean; drive the real flow.
7. REGRESSION  → confirm nothing adjacent broke; keep the new test.
8. REPORT      → root cause + fix + verification + any Decision Note.
```

---

## 1. Reproduce

- Capture exact steps, inputs, device/OS, and **flavor/env** (dev/stage/prod — some
  bugs are env-specific, see `.agents/docs/24_flavors.md`).
- Note the observed vs expected behavior and any error/log output.
- If it involves auth/network, check connectivity and token state.

## 2. Locate the owning layer

Ask "where does this behavior actually live?"

| Symptom | Likely layer |
|---|---|
| Wrong pixels/rebuild/nav | presentation (widget/Cubit/router) |
| Wrong business outcome/rule | domain (use case/entity) |
| Wrong data/parse/cache/error | data (data source/repo/model) |
| Wrong header/URL/token/env | core (interceptor/AppConfig/secure storage) |

Fix at the cause. A parsing bug is fixed in the model, not patched in the widget.

## 3. Root cause

State the mechanism in one or two sentences. Examples:
- "Stale `AuthAuthenticated` emitted because the login call wasn't wrapped in
  `runLatest`, so a superseded request still emitted."
- "`fromJson` read `json['avatar']` but the API nests it under `profile.avatar`."
- "Staging logs suppressed because `AppConfig._stageEnvData` is labeled
  `Environment.prod`."

## 4. Write a failing test

- Reproduce the bug at the correct seam (use case, repo, data source, or Cubit via
  `bloc_test`). See `.agents/docs/20_testing.md`.
- The test must fail before the fix and pass after.

```dart
blocTest<AuthCubit, AuthState>(
  'does not emit Authenticated for a superseded login',
  build: () => authCubit,
  act: (c) { c.login(email: 'a', password: '1'); c.login(email: 'b', password: '2'); },
  expect: () => [/* single terminal authenticated/error for the latest only */],
);
```

## 5. Fix minimally

- Change only what the root cause requires, in the owning layer.
- Reuse existing patterns (e.g. wrap in `runLatest`, add `Failure.handle`, correct
  the mapper).
- Do not bundle unrelated refactors (open a separate `chore/` PR for those).
- If the fix touches DI/models/env, run `build_runner`.

## 6. Verify

```bash
dart format .
flutter analyze
flutter test
```
Then **drive the real flow** (the screen/use case) to confirm the symptom is gone —
not just that a unit test passes.

## 7. Regression check

- Run the feature's full test file.
- Manually check adjacent behavior the fix could affect (e.g. logout after fixing
  login).
- Keep the new regression test.

## 8. Report

- Root cause (mechanism), the layer, the fix, and verification (commands + result +
  manual check).
- Note if the bug was env-specific or a stub-not-implemented case.
- Add a Decision Note if the fix changes a convention.

---

## Anti-patterns (don't)

- Patch the symptom in the widget while the cause is in data/domain.
- Add a `try/catch` that swallows the error instead of fixing it.
- "Fix" by widening types to `dynamic` or ignoring a lint.
- Bundle a big refactor into the bugfix PR.
- Mark done without reproducing or without a regression test.

## Do

- Reproduce first, test first, fix in the owning layer, verify by driving the flow.
- Keep the diff minimal and the branch `fix/<slug>`.

---

## Special cases in this codebase

- **Stale emits / races** → wrap the use-case call in `runLatest` + `isCanceled`
  guard (`.agents/docs/10`, `.agents/docs/15`).
- **Wrong error shown / crash on error** → ensure `Failure.handle` at the data edge
  and an error state implementing `FailureState` (`.agents/docs/14`).
- **Env-specific behavior** → check the active flavor and `AppConfig`
  (`.agents/docs/24`; note the known stage→prod mislabel).
- **Stub features** → the "bug" may be an unimplemented placeholder (e.g. hardcoded
  `categories`); implement the real use-case chain (`.agents/docs/30` example).

---

## Definition of done

Root cause understood and stated; failing test written then passing; fix minimal and
in the owning layer; analyze + tests green; real flow driven; regression test kept;
reported honestly.
