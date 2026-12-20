# AI_WORKFLOW.md — How AI Agents Work in SaudiGuide

> The operating loop for any AI agent making changes here. Follow it every task.
> Rules: `.agents/rules/AGENTS.md`. Context: `.agents/rules/PROJECT_CONTEXT.md`.

---

## The loop

```
1. UNDERSTAND  → read the task; read relevant .agents/docs/ + the auth reference; locate files.
2. PLAN        → state the layer(s) touched, files to add/change, and the shape.
3. CLARIFY     → if requirements are ambiguous, ASK before coding.
4. IMPLEMENT   → inside-out (domain → data → presentation → route); small diffs.
5. GENERATE    → run build_runner if DI/models/env changed.
6. VERIFY      → dart format; flutter analyze; flutter test. Fix until green.
7. SELF-REVIEW → run .agents/rules/REVIEW_CHECKLIST.md against your own diff.
8. REPORT      → summarize what changed, why, how verified, and any decisions.
```

---

## 1. Understand

- Restate the task in one sentence.
- Identify the feature and the layer(s) involved.
- Open the analogous code in `lib/features/auth/` and the matching `.agents/docs/` file.
- Never assume the stack — confirm against `.agents/rules/PROJECT_CONTEXT.md` (equatable not
  freezed, `pages/` not `screens/`, typed failures not `Either`).

## 2. Plan

Before writing code, output a short plan:
- Files to create/modify (with paths).
- The layer ownership for each piece of logic.
- The state shape (sealed variants) if presentation is involved.
- Any new DI registrations.

For non-trivial work, explain architectural choices before touching existing
structure (root `AGENTS.md`).

## 3. Clarify

Ask when: the endpoint/contract is unknown, the state lifecycle is unclear, a new
dependency seems required, or the change crosses feature boundaries. Do not invent
endpoints, fields, or packages.

## 4. Implement (inside-out)

Order (see `.agents/docs/28_feature_checklist.md`):
`entities → contract → use cases → models → endpoints → data sources → repo impl →
cubit + state → pages → widgets → route`.

Follow the canonical shapes in `.agents/rules/AGENTS.md` §2. Keep classes ≤200, methods ≤30,
widgets ≤150 lines. Reuse base classes/components.

## 5. Generate

If you added/changed injectables, models, or env:
```bash
dart run build_runner build --delete-conflicting-outputs
```
Never hand-edit generated files.

## 6. Verify

```bash
dart format .
flutter analyze      # must be clean
flutter test         # must pass
```
If you changed runtime behavior, exercise the actual flow where possible (drive the
screen / use case), not just tests.

## 7. Self-review

Run `.agents/rules/REVIEW_CHECKLIST.md`. Confirm: dependency direction, no I/O in wrong layer,
entities/models placement, `Failure.handle`, `runLatest` guard, sealed states, no
hardcoded strings/secrets, tests present.

## 8. Report

State: files changed, why, how verified (commands + result), and any Decision Notes.
Keep it factual — if tests fail or a step was skipped, say so.

---

## Guardrails (stop and reconsider if…)

- You're importing `dio`/`hive`/`firebase` into `domain/` or `presentation/`.
- A Cubit constructor takes a repository or data source.
- A model type appears in a Cubit/widget signature.
- You're about to `emit` after `await` without an `isCanceled` check.
- You're hardcoding a URL, string, color, or route path.
- You're editing a `*.g.dart` / `injection.config.dart` by hand.
- You're adding a Firebase package not already in `pubspec.yaml` without being asked.

Any of these ⇒ you're about to violate the architecture. Fix the approach.

---

## Diff hygiene

- One concern per change; separate refactors from features.
- Match surrounding style and comment density.
- Add `///` docs to new public APIs (root `AGENTS.md` §6.1).
- Update/extend tests in the same change as behavior.

---

## When blocked

- Missing info → ask a specific question (see `.agents/rules/PROMPTS.md`).
- Conflicting rules → root `AGENTS.md` > `.agents/rules/AGENTS.md` > `.agents/docs/`.
- Unknown API shape → propose a contract and confirm, don't guess and ship.

---

## Definition of done

See `.agents/rules/TASK_CHECKLIST.md`. In short: correct layers, typed errors, guarded emits,
no hardcoded/secret leaks, codegen fresh, analyze + tests green, behavior verified.
