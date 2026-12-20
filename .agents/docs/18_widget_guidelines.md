# 18 — Widget Guidelines

> How to build widgets in SaudiGuide: small, `const`, side-effect-free, localized,
> theme-driven, and documented to the `FlexibleElevatedButton` standard.

---

## Introduction

Widgets render state and capture input. They must not contain business logic,
networking, or storage access. Shared, cross-feature widgets live in
`core/components` (grouped by kind); feature-scoped widgets live in
`features/x/presentation/widgets`. This document defines structure, size, theming,
localization, and documentation requirements.

---

## Theory

A widget is a declarative description of UI for a given input. Keeping `build` pure
and widgets small makes rebuilds cheap and predictable, and makes each widget
independently testable. Composition (many small widgets) beats large monolithic
`build` methods.

---

## Architecture

```
core/components/            # shared widgets by kind
├── app_bar/ buttons/ container/ date_picker/ dialog/ dropdown/ icons/
├── images/ loading/ pages/ popup/ rating/ rows/ scaffold/ scroll/
└── text_fields/ texts/ views/

features/x/presentation/widgets/   # feature-scoped widgets
```

Reference component: `FlexibleElevatedButton` (canonical for docs + structure).

---

## Structure of a widget file

Use section banners (AGENTS.md §6.1). Standard sections:

```dart
/// A card that renders a single [Category] with its accent color and icon.
///
/// Displays [category.label] and resolves [category.icon]. Tapping invokes
/// [onTap]. Purely presentational — it holds no business logic.
///
/// Example usage:
/// ```dart
/// CategoryCard(category: category, onTap: () => context.push(route));
/// ```
class CategoryCard extends StatelessWidget {
  // ================================
  //          Widget Parameters
  // ================================

  /// The category to render. Required.
  final Category category;

  /// Invoked when the card is tapped. Optional.
  final VoidCallback? onTap;

  // ================================
  //          Constructor
  // ================================

  const CategoryCard({super.key, required this.category, this.onTap});

  // ================================
  //          Build
  // ================================

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: _CardBody(category: category), // extracted sub-widget
    );
  }
}
```

Rules:
- Widget files ≤ 150 lines; extract sub-widgets (`_CardBody`) when growing. Keep
  files small — a large `build` is a signal to split, not to scroll (AGENTS.md §1).
- **Reused widgets get their own file.** If a widget is used more than once within a
  feature, do not inline-duplicate it — extract it into its own file under
  `features/x/presentation/widgets/`. Cross-feature/shared widgets go in
  `core/components/` (AGENTS.md §1).
- Prefer `StatelessWidget`; use `StatefulWidget` only for genuine local UI state
  (animation controllers, text controllers).
- `const` constructors wherever possible.
- No side effects in `build`.
- Every widget is fully documented per §6.1 (`///` block + section banners).

---

## Theming

Colors, text styles, and shapes come from `AppTheme` (`core/theme`) and
`AppColors`/text-style extensions — never hardcoded.

```dart
// ✅
Text(title, style: context.textTheme.titleMedium);
Container(color: context.colorScheme.surface);
// ❌
Text(title, style: const TextStyle(fontSize: 16, color: Color(0xFF222222)));
```

Light and dark themes are provided (`AppTheme.lightTheme`, `AppTheme.darkTheme`,
`themeMode: ThemeMode.system`). Design widgets to work in both.

---

## Localization

All user-facing text uses localization keys via `easy_localization`.

```dart
Text(LocalizationKeys.login.tr());          // ✅
Text('Login');                              // ❌ hardcoded
```

RTL/LTR is handled by `easy_localization`; do not assume text direction. Locale
changes hot-restart via `flutter_phoenix`.

---

## State consumption in widgets

- Read via `BlocBuilder`/`BlocSelector`; do side effects in `BlocListener`.
- Prefer `BlocSelector` to scope rebuilds to the smallest value.
- Dispatch intents with `context.read<Cubit>().intent()`.

```dart
BlocSelector<CategoriesCubit, CategoriesState, bool>(
  selector: (s) => s is CategoriesLoading,
  builder: (context, isLoading) => isLoading ? const CategoriesShimmer() : const CategoriesGrid(),
);
```

---

## Shared components

Promote a widget to `core/components/<kind>` only when 2+ features use it. Shared
components must:
- Be fully documented to the `FlexibleElevatedButton` standard.
- Be theme- and locale-driven (no hardcoded colors/strings).
- Expose a small, typed parameter surface with `///` docs on each param.

---

## Responsiveness

The app wraps content in a `ResponsiveScope` (`core/utils/responsive`) and disables
text scaling (`textScaler: TextScaler.noScaling` in `app.dart`). Use responsive
helpers/extensions rather than magic pixel values; support varying screen sizes.

---

## Dependency Graph

```
Page ─► BlocProvider(Cubit) ─► BlocBuilder/Selector ─► Widget(s)
Widget ─► AppTheme / AppColors / text-style extensions
Widget ─► LocalizationKeys.*.tr()
Widget ─► context.read<Cubit>().intent()  (no direct I/O)
```

## ASCII Diagram — widget composition

```
CategoriesListPage
 ├─ BlocSelector(isLoading) → CategoriesShimmer | CategoriesGrid
 │                                   └─ CategoryCard (const) × N
 └─ buildErrorListener → FailureDialog
```

## Real-world Example

`categories` splits UI into `CategoriesGrid`, `CategoryCard`, and `SubCategoryTile`,
each small and `const`-friendly, so a state change re-renders only the affected
subtree.

## Best Practices

- Extract sub-widgets aggressively; keep `build` shallow.
- `const` everything that is constant.
- Drive visuals from theme + localization.
- Keep animation/text controllers in `StatefulWidget` and dispose them.

## Anti-patterns

- Business logic, networking, or repository access in a widget.
- Hardcoded colors/sizes/strings.
- 300-line `build` methods.
- `setState` for business state.

## Do / Don't

| Do | Don't |
|----|-------|
| `const CategoryCard(...)` | `Container(color: Color(0xFF...))` |
| `LocalizationKeys.x.tr()` | `'Hardcoded'` |
| `BlocSelector` for one value | `BlocBuilder` over whole tree |
| Extract sub-widgets | Monolithic `build` |

## Bad Example

```dart
// ❌ I/O + hardcoded style + huge build + setState business state
class _State extends State<HomePage> {
  void initState() { Dio().get('/home').then((r) => setState(() => data = r.data)); }
  Widget build(_) => Text('Welcome', style: TextStyle(color: Color(0xFF000000)));
}
```

## Refactoring Example

Move the fetch to `HomeCubit`, replace the hardcoded style with
`context.textTheme.titleLarge`, wrap the text in `LocalizationKeys.welcome.tr()`,
and split the tree into `const` sub-widgets.

## Interview Notes

- Widgets are pure functions of state; side effects belong in listeners/Cubits.
- `const` + `BlocSelector` are the two biggest rebuild-cost levers.

## Performance Notes

- `const` widgets are cached and skip rebuilds.
- Narrow `BlocSelector` scopes; extract subtrees.
- Use `cached_network_image` and `shimmer` for images/placeholders.
- Large lists use `ListView.builder`/pagination, not eager builds.

## Security Notes

Widgets render only user-safe, localized text; never display tokens or raw errors.

## Testing Notes

- Widget-test with a mocked Cubit; verify per-state rendering.
- Golden tests for shared components (light + dark, LTR + RTL).

## PR Checklist

- [ ] Widget ≤150 lines; sub-widgets extracted.
- [ ] `const` used; no side effects in `build`.
- [ ] Theme + localization only (no hardcoded colors/strings).
- [ ] Shared components documented to the reference standard.

## Architecture Checklist

- [ ] No I/O in widgets.
- [ ] State read via Bloc widgets; intents via `read`.
- [ ] Shared vs feature-scoped placement correct.

## References

- [08_presentation_layer.md](08_presentation_layer.md) · [16_coding_style.md](16_coding_style.md) · [21_performance.md](21_performance.md) · Root `AGENTS.md` §6.1

## Decision Notes

- **DN-18** `FlexibleElevatedButton` is the canonical component reference; text
  scaling is disabled app-wide and content is wrapped in `ResponsiveScope`.

## Summary

Widgets are small, `const`, side-effect-free, theme- and localization-driven, and
documented to the `FlexibleElevatedButton` standard. Shared widgets live in
`core/components` by kind; feature widgets in `presentation/widgets`. Read state via
`BlocSelector`/`BlocBuilder`, do side effects in listeners, dispatch intents via
`read`, and never put logic or I/O in a widget.
