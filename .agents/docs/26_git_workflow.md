# 26 — Git Workflow

> Branching, commits, and pull requests for SaudiGuide. Small, atomic, reviewable
> changes; protected `main`; codegen-aware diffs.

---

## Introduction

The Git workflow keeps history clean, changes reviewable, and releases traceable.
SaudiGuide uses short-lived typed branches off `dev`, squash-or-atomic commits,
required PRs for non-trivial work, and protected `main`. Generated files are
committed but never hand-edited.

---

## Theory

Version control is a communication tool. Small, single-purpose commits and PRs let
reviewers reason locally, bisect bugs precisely, and revert safely. Mixing refactors
with features or formatting with logic destroys these properties.

---

## Branching model

```
main        ──────●────────────●───────────●──   (protected, release-tagged)
                   ▲            ▲           ▲
dev         ──●────┴──●────●────┴──●───●────┴──   (integration)
              ▲       ▲    ▲       ▲   ▲
feature/*  ──●─┘   fix/* ┘ │   chore/*┘ │
                           └ feature/* ┘
```

Branch prefixes (from root `AGENTS.md` §10):

| Prefix | Purpose |
|--------|---------|
| `feature/*` | New capability |
| `fix/*` | Bug fix |
| `chore/*` | Tooling, deps, docs, refactors with no behavior change |

Branch names: `feature/store-details`, `fix/login-stale-emit`, `chore/bump-dio`.
Branch off `dev`; open PRs into `dev`; release by merging `dev → main`.

---

## Commit conventions

- Small, atomic, reversible; one logical change per commit.
- Imperative subject ≤ 72 chars; body explains *why*, not *what*.
- Recommended Conventional Commits: `feat:`, `fix:`, `chore:`, `refactor:`,
  `test:`, `docs:`, `perf:`.
- Do not mix refactors + feature work + unrelated formatting in one commit/PR.

```
feat(auth): cancel stale login via runLatest

Prevents a slow first login from emitting AuthAuthenticated after a
newer attempt. Uses OperationRunner.runLatest keyed by AuthOperation.login.
```

---

## Generated files

Commit generated files (`injection.config.dart`, `*.g.dart`, `env.g.dart`) but never
edit them by hand. Regenerate before committing:

```bash
dart run build_runner build --delete-conflicting-outputs
```

A PR that changes DI/models without regenerated output will fail CI's codegen gate
([25_ci_cd.md](25_ci_cd.md)).

---

## Pull requests

- Required for all non-trivial changes.
- Keep diffs small and cohesive; one concern per PR.
- Fill the PR description: what, why, how tested, screenshots for UI.
- Link the issue/task; note any `Decision Notes` for architectural changes.
- Ensure analyzer/tests/build pass locally before requesting review.
- Explain any architectural decision before changing existing structure (AGENTS.md).

PR title mirrors the commit convention: `feat(offers): add offers list pagination`.

---

## Rebasing & merging

- Prefer rebase to keep a linear feature history; resolve conflicts locally.
- Squash trivial "fix review" commits before merge.
- `main` is protected: no direct pushes; merge only via reviewed PR; tag releases
  on `main`.

---

## Dependency Graph (change lifecycle)

```
feature/* branch ─► commits (atomic) ─► PR into dev ─► CI + review ─► merge
dev ─► (release) ─► PR/merge into main ─► tag v* ─► Release pipeline
```

## ASCII Diagram — PR gate

```
open PR ─► CI(format/codegen/analyze/test) ─► reviewer approves ─► squash/rebase ─► merge to dev
                     │ fail                          │ request changes
                     └──────── fix & push ───────────┘
```

## Real-world Example

A `chore/extract-category-card` PR that only moves a widget to `core/components`
contains no logic change, is trivially reviewable, and can be reverted without
touching feature behavior — the payoff of separating refactors from features.

## Best Practices

- One concern per branch/PR/commit.
- Regenerate codegen before committing.
- Write the "why" in commit bodies.
- Keep PRs under a few hundred lines where possible.
- Branch off and target `dev`; release via `main`.

## Anti-patterns

- Giant "misc improvements" PRs.
- Editing generated files by hand.
- Mixing formatting with logic.
- Direct commits to `main`.

## Do / Don't

| Do | Don't |
|----|-------|
| `feature/x`, `fix/y`, `chore/z` | `my-branch`, `test2` |
| Atomic commits | "wip", "stuff" |
| Regenerate before commit | Hand-edit `*.g.dart` |
| PR into `dev` | Push to `main` |

## Bad Example

```
commit: "updates"  (touches 40 files: a feature + a refactor + formatting + a dep bump)
```

## Refactoring Example

Split the above into: `chore/bump-dio`, `refactor/extract-network-module`,
`feat/offers-pagination` — three small, reviewable PRs.

## Interview Notes

- Atomic history enables `git bisect` and clean reverts.
- Separating refactor from feature keeps blast radius small.

## Performance Notes

Small PRs review faster and reduce merge-conflict churn; CI runs are quicker on
focused diffs.

## Security Notes

- Never commit `.env.*` or signing keys.
- Scrub secrets from commit history if leaked (rotate keys immediately).
- Protected `main` + required reviews prevent unreviewed changes shipping.

## Testing Notes

Include/adjust tests in the same PR as the behavior change; CI runs `flutter test`
on every PR.

## PR Checklist

- [ ] Branch is `feature/*`, `fix/*`, or `chore/*` off `dev`.
- [ ] Commits atomic; messages explain why.
- [ ] Codegen regenerated and committed.
- [ ] No secrets; analyzer/tests pass.
- [ ] One concern; refactors separated from features.

## Architecture Checklist

- [ ] No mixed refactor/feature/format in one PR.
- [ ] Architectural changes explained in the PR.
- [ ] Generated files untouched by hand.

## References

- [25_ci_cd.md](25_ci_cd.md) · [27_code_review.md](27_code_review.md) · [29_release_process.md](29_release_process.md) · Root `AGENTS.md` §10

## Decision Notes

- **DN-26** Integration happens on `dev`; `main` is the release branch and is
  protected. Conventional Commits are recommended to power changelogs/automation.

## Summary

Work on short-lived `feature/*`, `fix/*`, `chore/*` branches off `dev`; make atomic,
well-described commits; regenerate codegen before committing; open small,
single-concern PRs into `dev`; and release by merging to a protected, tagged `main`.
Never hand-edit generated files or commit secrets.
