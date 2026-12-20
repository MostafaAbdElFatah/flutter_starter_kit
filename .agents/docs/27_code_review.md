# 27 — Code Review

> How to review (and be reviewed) in SaudiGuide. Architecture-first, then
> correctness, then style. This is the human gate that complements CI.

---

## Introduction

Code review protects architectural integrity and correctness. Reviewers verify the
Dependency Rule, layer boundaries, error handling, state management, and
documentation before approving. CI covers format/analyze/test; review covers the
things a machine can't: is this the right design, in the right layer, named and
documented correctly, and does it actually work?

---

## Theory

Most defects and most architectural erosion enter through changes that "work" but
sit in the wrong layer or duplicate existing abstractions. Review is where those are
caught. A good review is specific, prioritized (architecture > correctness > style),
and kind.

---

## Review order (triage)

```
1. Architecture & boundaries   (blocking)
2. Correctness & error handling(blocking)
3. State & concurrency         (blocking)
4. Security                    (blocking)
5. Tests                       (blocking if behavior changed)
6. Naming & docs               (should-fix)
7. Style & nits                (non-blocking; defer to formatter/lints)
```

---

## Architecture review (blocking)

- Does the change respect **presentation → domain ← data**? Any inward violation?
- Entities immutable + JSON-free? DTOs confined to `data/`?
- Repository contract in `domain/`, impl `@LazySingleton(as: …)` in `data/`?
- Use cases single-action; Cubits inject use cases (not repositories)?
- No Dio/Hive/Firebase outside `data`/`core/infrastructure`/`core/services`?
- Reuses existing base classes/components before adding new ones?

## Correctness & error handling (blocking)

- All repo `catch` blocks map via `Failure.handle`?
- Data sources throw `ServerException` on non-success; offline handled by base?
- No raw exception escaping to domain/UI?
- Edge cases: empty, error, offline, cancellation covered?

## State & concurrency (blocking)

- States sealed, immutable, Equatable; error implements `FailureState`?
- Async via `runLatest` with an `isCanceled` guard before emit?
- Rebuild scope narrowed (`BlocSelector`) where relevant?
- Cubit `@injectable`, provided at route?

## Security (blocking)

- No secrets in source; tokens via secure storage; no token/PII logging?
- Credentials injected by interceptor, not per call?

## Tests (blocking if behavior changed)

- Use cases/repos/data sources unit-tested; Cubits `bloc_test`ed?
- Error/empty/cancellation paths covered?

## Naming & docs (should-fix)

- Names follow [17_naming_conventions.md](17_naming_conventions.md)?
- Public APIs have `///` docs + section banners (AGENTS.md §6.1)?

## Style & nits (non-blocking)

- Defer to `dart format`/`flutter analyze`; comment sparingly.

---

## Reviewer etiquette

- Prefix nits with `nit:`; mark blockers clearly.
- Explain *why*, link the relevant doc (e.g. "see 05_dependency_rule.md").
- Suggest concrete fixes, not just problems.
- Approve when blocking items are resolved; don't gatekeep on taste.

## Author etiquette

- Keep PRs small and single-concern.
- Self-review first; annotate non-obvious choices.
- Respond to every comment; resolve or discuss.
- Re-request review after substantive changes.

---

## Dependency Graph (review as a gate)

```
PR ─► CI (format/codegen/analyze/test) ─► human review (architecture→correctness→style) ─► merge
```

## ASCII Diagram — decision flow

```
Change in right layer? ── no ──► request changes (blocking, cite 05)
        │ yes
Errors mapped to Failure? ── no ──► request changes (cite 14)
        │ yes
State sealed + runLatest? ── no ──► request changes (cite 10/15)
        │ yes
Tests for behavior? ── no ──► request changes (cite 20)
        │ yes
Docs/naming ok? ── no ──► should-fix comments
        │ yes
Approve
```

## Real-world Example

A PR adds `ProfileCubit` that injects `ProfileRepository` directly. The reviewer
blocks it citing [05_dependency_rule.md](05_dependency_rule.md) and
[06_domain_layer.md](06_domain_layer.md): introduce `GetProfileUseCase` and inject
that. The change lands correctly on the second pass.

## Best Practices

- Review architecture first; a well-styled violation is still a violation.
- Cite the doc; make review a teaching moment.
- Keep feedback specific and actionable.
- Timebox reviews; small PRs make this easy.

## Anti-patterns

- Rubber-stamp approvals.
- Bikeshedding style while ignoring a layering violation.
- Vague comments ("this feels off").
- Blocking on personal preference.

## Do / Don't

| Do | Don't |
|----|-------|
| Block on boundary violations | Block on formatting (CI does it) |
| `nit:` for minor points | Treat every comment as blocking |
| Cite docs | Assert without rationale |
| Verify tests exist | Approve untested behavior |

## Bad Example

> "LGTM 👍" — on a 600-line PR mixing a feature, a refactor, and a Dio call in a
> widget.

## Refactoring Example

Split the review: request the PR be broken up (26), then review each focused PR
against the checklists above.

## Interview Notes

- Review priority: architecture > correctness > security > tests > style.
- The reviewer's job is to protect the Dependency Rule and catch what CI can't.

## Performance Notes

Flag obvious rebuild/perf issues (top-level `BlocBuilder`, eager lists, uncached
images), but defer micro-optimizations to profiling.

## Security Notes

Every review checks for secrets, token handling, and logging hygiene — these are
blocking regardless of feature urgency.

## Testing Notes

If behavior changed without tests, that's a blocking comment. Verify tests assert
behavior, not internals.

## PR Checklist (reviewer)

- [ ] Boundaries and dependency direction respected.
- [ ] Errors mapped to `Failure`; no raw exceptions escape.
- [ ] States sealed; `runLatest` used; rebuilds scoped.
- [ ] Security: no secrets/token leaks.
- [ ] Tests present for behavior changes.
- [ ] Naming + docs conform.

## Architecture Checklist

- [ ] No inward layer imports outward.
- [ ] Contracts vs impls correct; DI annotations right.
- [ ] Reuses existing abstractions.

## References

- [05_dependency_rule.md](05_dependency_rule.md) · [14_error_handling.md](14_error_handling.md) · [20_testing.md](20_testing.md) · [28_feature_checklist.md](28_feature_checklist.md) · [rules/REVIEW_CHECKLIST.md](../rules/REVIEW_CHECKLIST.md)

## Decision Notes

- **DN-27** Reviews are architecture-first and cite the relevant `docs/` file so
  standards are enforced consistently by humans and referenced by AI reviewers.

## Summary

Review in priority order: architecture and boundaries, correctness and error
handling, state/concurrency, security, tests, then naming/docs, and leave style to
CI. Block on boundary and correctness violations, cite the relevant doc, keep
feedback specific and kind, and require tests for behavior changes.
