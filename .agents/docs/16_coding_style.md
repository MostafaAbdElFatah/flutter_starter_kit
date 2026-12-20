# 16 — Coding Style

> Enforceable style rules for SaudiGuide. These are checked in review and by
> `flutter analyze` (via `flutter_lints`). AI agents must generate code that
> already conforms.

---

## Introduction

Consistent style makes code reviewable and diff-friendly, and lets AI agents match
the house style automatically. This document codifies size limits, language rules,
formatting, and documentation requirements already used in the codebase (see the
root `AGENTS.md` §6 and §6.1).

---

## Theory

Style is not aesthetics; it is cognitive load management. Small files, single
responsibilities, `final`/`const` by default, and no `dynamic` reduce the surface a
reader must hold in their head and the number of states the analyzer must consider.

---

## Size limits

| Unit | Max | Action if exceeded |
|------|-----|--------------------|
| Class | 200 lines | Split by responsibility |
| Method | 30 lines | Extract private helpers |
| Widget | 150 lines | Extract sub-widgets |
| File | 1 primary responsibility | Split the file |

One responsibility per class. One reason to change.

---

## Language rules

- Prefer `final`; prefer `const` for compile-time constants and widgets.
- **Never** use `dynamic` (use generics or explicit types). `Object?` only when
  genuinely unknown, and narrow immediately.
- **Never** use `print` — use `Log` ([utils/log.dart](../lib/core/utils/log.dart)).
- **Never** ignore analyzer warnings; fix or justify with a scoped `// ignore:` and
  a reason.
- Null-safety is explicit and intentional; avoid nullable design when a non-null
  invariant is possible.
- Use extension methods to add behavior without inheritance.
- Extract duplicated code (DRY) into `core/extensions` or shared helpers.

```dart
// ✅
final int count = items.length;
const SizedBox(height: 8);
Log.info('loaded ${items.length} items');

// ❌
var count = items.length;         // prefer final + type when clear
dynamic value = fetch();          // no dynamic
print('loaded');                  // no print
```

---

## Formatting

- `dart format` is authoritative; run before committing.
- Trailing commas on multi-arg calls/params for readable diffs.
- Imports: package imports first, then relative; remove unused imports.
- Prefer the `core/core.dart` barrel for common imports in feature files (without
  smuggling cross-layer types).

---

## Immutability

- Models and states are immutable; expose `copyWith`.
- Entities are `const`-constructible where possible.
- Collections in state are treated as immutable; produce new lists on change.

---

## Documentation standards (from AGENTS.md §6.1)

- **Fully document every line you write.** No code lands undocumented: public
  surfaces get `///` dartdoc, and non-obvious logic gets an inline `//` explaining
  intent. Write docs as you write the code, not after (AGENTS.md §1).
- Every public class, widget, use case, repository contract, Cubit/Bloc, and data
  source has a `///` dartdoc block: one-line summary, purpose paragraph, documented
  constructor params, and at least one `/// Example usage:` code block.
- Every public field/param has a `///` doc stating meaning, required/optional, and
  constraints.
- Non-trivial class files use section banners of consistent width:

```dart
// ================================
//          Dependencies
// ================================
```

  Standard widget sections: `Widget Parameters`, `Constructor`, `Build`,
  `Helper Methods`. Add `State Helpers`, `Event Handlers`, `Listeners` as needed.
- Private helpers/getters carry at least one `///` or `//` explaining intent.
- `FlexibleElevatedButton` is the canonical documentation reference; new shared
  components must match its completeness.

---

## Naming (summary; full rules in 17)

- Types (classes, enums, typedefs, extensions): `PascalCase`.
- Members, params, locals: `camelCase`.
- Files/folders: `snake_case`.
- Booleans read as predicates: `isLoading`, `hasUser`, `canRetry`.

---

## Dependency Graph (style enforcement)

```
dart format ──► analyzer (flutter_lints) ──► review (AGENTS.md §6/§6.1)
     └────────────── CI blocks merge on failure ──────────────┘
```

## ASCII Diagram — refactor when a class grows

```
Class > 200 lines?  ── yes ──► extract collaborators / split responsibilities
Method > 30 lines?  ── yes ──► extract private helpers
Widget > 150 lines? ── yes ──► extract sub-widgets (const where possible)
```

## Real-world Example

`AuthCubit` keeps each intent method small and delegates work to use cases; it never
inlines networking. Widgets extract cards/tiles (e.g. `category_card.dart`,
`sub_category_tile.dart`) to stay under the widget size limit and narrow rebuilds.

## Best Practices

- Name by intent, not implementation (`loadCategories`, not `callApiThenSetList`).
- Keep functions pure where feasible; isolate side effects.
- Prefer composition (mixins like `OperationRunner`) over inheritance.
- Add `///` docs as you write, not after.

## Anti-patterns

- 500-line "manager" classes.
- `dynamic` maps threaded through business logic.
- `print` debugging left in code.
- Suppressing lints without justification.

## Do / Don't

| Do | Don't |
|----|-------|
| `final`, `const` | `var` when type is clear/omitted needlessly |
| `Log.info(...)` | `print(...)` |
| Extract at limits | Let files sprawl |
| Extension methods | Utility god-classes |

## Bad Example

```dart
// ❌ dynamic, print, no docs, giant method
dynamic handle(data) {
  print(data);
  // 80 lines of mixed parsing + UI + navigation …
}
```

## Refactoring Example

Split a 300-line page: extract the header, list, and footer into `const`
sub-widgets under `presentation/widgets/`, move state logic into the Cubit, and
replace `print` with `Log`.

## Interview Notes

- Size limits are a forcing function for single responsibility.
- `final`/`const` improve both correctness and rebuild performance.

## Performance Notes

`const` widgets are canonicalized and skip rebuilds; `final` enables compiler
optimizations and prevents accidental reassignment.

## Security Notes

No secrets in source; no `print` of tokens/PII. `Log` is debug/non-prod gated.

## Testing Notes

Small methods and pure functions are directly unit-testable; extracted widgets are
independently widget-testable.

## PR Checklist

- [ ] `dart format` applied; `flutter analyze` clean.
- [ ] Size limits respected.
- [ ] No `dynamic`/`print`; no unjustified `// ignore:`.
- [ ] Public APIs documented per §6.1; section banners present.

## Architecture Checklist

- [ ] One responsibility per class/file.
- [ ] Immutable models/states with `copyWith`.
- [ ] Duplicated logic extracted.

## References

- [17_naming_conventions.md](17_naming_conventions.md) · [18_widget_guidelines.md](18_widget_guidelines.md) · Root `AGENTS.md` §6/§6.1

## Decision Notes

- **DN-16** The project standardizes on `flutter_lints` (see
  `analysis_options.yaml`). Additional rules are enforced socially via AGENTS.md;
  tightening the lint set is a tracked improvement.

## Summary

Keep classes ≤200, methods ≤30, widgets ≤150 lines, one responsibility each. Prefer
`final`/`const`; never `dynamic` or `print`; never ignore warnings. Document public
APIs with `///` and section banners per AGENTS.md §6.1, format with `dart format`,
and extract duplication into extensions. Style is enforced by analyzer + review.
