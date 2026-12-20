# 21 — Performance

> Performance is an architectural property, not an afterthought. This document
> codifies the rebuild, isolate, list, image, and startup practices already built
> into SaudiGuide.

---

## Introduction

Mobile performance is dominated by three costs: unnecessary widget rebuilds,
main-isolate blocking, and eager loading of large data/images. SaudiGuide addresses
each structurally: `BlocSelector`/`const` for rebuilds, isolate parsing for JSON,
pagination for lists, and cached/lazy images. This document is the reference for
keeping the app at 60/120 fps.

---

## Theory

Flutter rebuilds the smallest subtree whose input changed. If state is coarse and
`BlocBuilder` sits high in the tree, small changes rebuild large subtrees. If heavy
work runs on the UI isolate, frames drop. The remedy is to narrow rebuild scope,
move CPU work off the UI isolate, and never load more than the screen needs.

---

## Architecture — where performance is handled

```
Rebuild scope   → BlocSelector / const widgets / widget extraction (presentation)
CPU off-thread  → IsolateAPIResponseParser (network parsing)
List volume     → PaginationParams / PaginatedResult / ListPaginatedState
Images          → cached_network_image + shimmer placeholders
Startup         → lazySingleton DI + single Hive.initFlutter()
Concurrency     → runLatest cancels stale work
Text scaling    → disabled app-wide (deterministic layout)
```

---

## Rebuild minimization

- Prefer `BlocSelector<Cubit, State, T>` to rebuild only on a derived value.
- Make widgets `const`; extract sub-widgets to isolate rebuilds.
- Keep `BlocBuilder` low in the tree, near what actually changes.
- `Equatable` on states prevents redundant emits (equal states don't rebuild).

```dart
// Rebuild only when the loading flag flips, not on every state change.
BlocSelector<CategoriesCubit, CategoriesState, bool>(
  selector: (s) => s is CategoriesLoading,
  builder: (context, isLoading) => isLoading ? const CategoriesShimmer() : const CategoriesGrid(),
);
```

---

## Off-isolate parsing

`IsolateAPIResponseParser` parses response JSON in an isolate (via `PayloadParser`),
with a logged fallback to the main isolate on failure. Large lists therefore don't
jank the UI thread.

```dart
return _payloadParser.parse<T>(input: {...}, parser: IsolateAPIResponseParser._parseInIsolate);
```

Guidance: keep mappers pure and isolate-safe (no `BuildContext`, no closures over
non-transferable objects).

---

## Lists & pagination

Use the shared pagination primitives for any non-trivial list:

```dart
final params = PaginationParams(page: state.nextPage, limit: 20);
final result = await getList<StoreModel>(target: endpoints.list(params.toQueryParams()), mapper: StoreModel.fromJson);
```

- Render with `ListView.builder`/`GridView.builder` (lazy).
- Track `hasMore`/`currentPage` via `ListPaginatedState<T>`.
- Load the next page on scroll threshold, not all at once.

---

## Images & media

- `cached_network_image` for remote images (memory + disk cache).
- `shimmer`/`shimmer_animation` placeholders during load.
- `flutter_svg` for vector assets.
- Size images to their display box; avoid decoding full-res into small widgets.
- Dispose `VideoPlayerController`s (reels) promptly.

---

## Concurrency & cancellation

`runLatest` cancels superseded operations (e.g. fast typing in search), preventing
wasted network calls and stale rebuilds. Base Cubits cancel all in-flight work on
`close()`.

---

## Startup

- DI uses `lazySingleton`, so most objects are constructed on first use.
- `Hive.initFlutter()` runs once inside `configureDependencies()`.
- Keep `main()` lean; defer non-critical initialization.
- Consider deferring Firebase/notification setup until after first frame where UX
  allows.

---

## Dependency Graph (perf levers)

```
State(Equatable) ─► BlocSelector ─► minimal rebuild
APIClient ─► IsolateParser ─► UI thread free
DataSource ─► getList(PaginationParams) ─► bounded memory
Widget ─► cached_network_image ─► no re-decode/refetch
Cubit ─► runLatest ─► no stale work
```

## ASCII Diagram — rebuild scope

```
Page
 ├─ BlocSelector(isLoading) ── rebuilds on flag flip only
 │    └─ Shimmer | Grid
 └─ const Footer ───────────── never rebuilds
(vs. BlocBuilder at Page root → whole page rebuilds on any state change)
```

## Real-world Example

The reels feature plays video and must avoid jank: controllers are created/disposed
per visible item, images use cached loaders with shimmer, and list data paginates —
so scrolling never blocks on network or decode.

## Best Practices

- Default to `BlocSelector`; reserve `BlocBuilder` for genuinely full-state UI.
- `const` everything constant.
- Paginate every list that can exceed a screen.
- Cache and right-size images.
- Keep mappers pure for isolate parsing.

## Anti-patterns

- `BlocBuilder` at the top of a large tree.
- Parsing large payloads synchronously.
- `ListView(children: [...])` for long lists.
- Full-resolution images in thumbnails.
- Heavy work in `build` or constructors of eagerly-resolved singletons.

## Do / Don't

| Do | Don't |
|----|-------|
| `BlocSelector` | `BlocBuilder` at root |
| `ListView.builder` + pagination | Eager full-list build |
| `cached_network_image` | `Image.network` uncached |
| `runLatest` | Fire-and-forget duplicate calls |

## Bad Example

```dart
// ❌ whole page rebuilds; eager list; uncached images
BlocBuilder<StoresCubit, StoresState>(builder: (c, s) => ListView(children: s.stores.map((x) => Image.network(x.img)).toList()));
```

## Refactoring Example

Switch to `BlocSelector` for the changing slice, `ListView.builder` with
pagination, and `cached_network_image` with a shimmer placeholder.

## Interview Notes

- Rebuild scope is the #1 Flutter perf lever; `BlocSelector` + `const` control it.
- Isolate parsing keeps the UI thread free during large deserializations.

## Performance Notes (profiling)

- Profile in `--profile` mode, not debug.
- Use DevTools timeline, "Rebuild counts", and the raster/UI thread charts.
- Watch for `jank` on scroll and image decode; verify pagination bounds memory.

## Security Notes

Performance shortcuts must not disable TLS, cache sensitive payloads to disk
unencrypted, or log large responses in release (`PrettyDioLogger` is debug-only).

## Testing Notes

- Add golden/perf regression checks for critical scroll surfaces where feasible.
- Assert pagination requests the correct next page and stops at `hasMore == false`.

## PR Checklist

- [ ] Rebuilds scoped (`BlocSelector`/`const`/extraction).
- [ ] Lists lazy + paginated.
- [ ] Images cached and right-sized.
- [ ] No heavy synchronous work on the UI isolate.

## Architecture Checklist

- [ ] Parsing off-isolate.
- [ ] Cancellation via `runLatest`.
- [ ] Startup work minimized/deferred.

## References

- [08_presentation_layer.md](08_presentation_layer.md) · [13_networking.md](13_networking.md) · [18_widget_guidelines.md](18_widget_guidelines.md) · [19_state_management.md](19_state_management.md)

## Decision Notes

- **DN-21** Isolate parsing has a main-isolate fallback (logged) to guarantee
  correctness even if isolate transfer fails; text scaling is disabled app-wide for
  deterministic layout/perf.

## Summary

Performance is built into the architecture: narrow rebuilds with
`BlocSelector`/`const`, parse JSON off the UI isolate, paginate lists, cache and
right-size images, and cancel stale work with `runLatest`. Profile in profile mode
and keep the UI thread free of heavy synchronous work.
