# 10 — Bloc & Cubit Guidelines

> How SaudiGuide manages state: Cubit by default, Bloc for event-stream concerns,
> both on project base classes with cancellation and safe emit.

---

## Introduction

State management is standardized on `flutter_bloc`. The default tool is **Cubit**
(imperative methods → emit states). **Bloc** (events → transformers → states) is
used where event-stream semantics matter: debounced search, throttled scroll,
concurrent request policies. Both extend project base classes that add
cancellation-safe async and safe emit.

---

## Theory

- **Cubit** exposes methods; you call `emit`. Ideal for request/response screens.
- **Bloc** consumes events through `EventTransformer`s (`bloc_concurrency` +
  `rxdart`), enabling `restartable`, `droppable`, `debounce`, `throttle`. Ideal
  when the *sequence* of events must be shaped.

Choose Cubit unless you need transformers. Do not add Bloc ceremony to a
request/response screen.

---

## Architecture

```
core/infrastructure/presentation/
├── cubits/base_cubit.dart      # BaseCubit<State> with OperationRunner
├── blocs/base_bloc.dart        # BaseBloc<Event,State> with debounce helpers
└── states/{failure_state.dart, list_paginated_state.dart}

core/common/operation_runner.dart  # runLatest / OperationResult
```

---

## BaseCubit

Provides `static of`, safe `emit` (suppressed after close), `tryEmit`, and cancels
in-flight operations on `close()` via the `OperationRunner` mixin.

```dart
abstract class BaseCubit<StateType> extends Cubit<StateType> with OperationRunner {
  BaseCubit(super.initialState);
  static T of<T extends Cubit<dynamic>>(BuildContext context, {bool listen = false}) =>
      BlocProvider.of<T>(context, listen: listen);
  bool tryEmit(StateType state) { if (!isClosed) emit(state); return !isClosed; }
  @override void emit(StateType state) { if (!isClosed) super.emit(state); }
  @override Future<void> close() async { await cancelLatestOperations(); return super.close(); }
}
```

### `runLatest` and `OperationResult`

`runLatest(key, future)` runs an async op keyed by a semantic action, cancels any
prior op with the same key, and returns an `OperationResult`. This prevents stale
emits (e.g. a slow first request overwriting a fast second one).

```dart
final result = await runLatest<User>(AuthOperation.login, _loginUseCase(creds));
if (result.isCanceled) return;               // superseded → drop
emit(AuthAuthenticated(result.requireValue<User>()));
```

`OperationResult` is a sealed type: `OperationSuccess<T>` (has `value`) or
`OperationCanceled` (`isCanceled == true`). Use `requireValue<T>()` after checking
`isCanceled`. For `Future<void>` ops, only check `isCanceled`.

---

## Cubit pattern (canonical)

```dart
@injectable
class CategoriesCubit extends BaseCubit<CategoriesState> {
  final GetCategoriesUseCase _getCategoriesUseCase;
  CategoriesCubit({required GetCategoriesUseCase getCategoriesUseCase})
      : _getCategoriesUseCase = getCategoriesUseCase, super(const CategoriesInitial());
  static CategoriesCubit of(BuildContext context, {bool listen = false}) => BaseCubit.of(context, listen: listen);

  Future<void> loadCategories() async {
    emit(const CategoriesLoading());
    try {
      final result = await runLatest<List<Category>>(
        CategoriesOperation.loadCategories, _getCategoriesUseCase(const NoParams()));
      if (result.isCanceled) return;
      emit(CategoriesLoaded(categories: result.requireValue<List<Category>>()));
    } catch (error) {
      emit(CategoriesError(errorMessage: error.toString()));
    }
  }
}

enum CategoriesOperation { loadCategories }
```

Rules:
- One enum of operation keys per Cubit for `runLatest`.
- `emit(Loading)` before async work; `if (result.isCanceled) return;` after.
- `catch` maps to an error state (implementing `FailureState`).
- `@injectable` on the Cubit (factory scope — a new instance per provide).

---

## Paginated fetch-list pattern (canonical)

Any method that fetches a **paginated list** (infinite scroll / load-more) follows
this exact shape. The first page replaces the state with a fresh `Loading` →
`Loaded`; subsequent pages **append** onto the existing `Loaded` state and toggle
its `isLoading` flag instead of throwing the list away.

The `Loaded` state extends [`ListPaginatedState<T>`](../../lib/core/infrastructure/presentation/states/list_paginated_state.dart)
(items, currentPage, hasMore, isLoading), carries the `params` used to fetch it,
and exposes `copyWith`. Build the first page with the `.paginated(result)`
constructor so `hasMore` is derived automatically.

```dart
/// Emitted when the home categories have been loaded successfully.
///
/// Extends [ListPaginatedState] so the grid can paginate (load-more) while
/// keeping already-loaded items. Carries the [params] used to fetch the current
/// page so the next page can be requested with the same filters.
final class CategoriesLoaded extends ListPaginatedState<Category>
        implements CategoriesState {
  /// Creates a loaded state from explicit pagination values.
  const CategoriesLoaded({
    required super.items,
    super.currentPage = 1,
    super.hasMore = false,
    super.isLoading = false,
    required this.params,
  });

  /// The parameters used to fetch the currently loaded page.
  final ParentCategoriesParams params;

  /// Creates the first-page loaded state from a [PaginatedResult].
  CategoriesLoaded.paginated(
          super.result, {
            required this.params,
            super.isLoading,
          }) : super.paginated();

  /// The ordered category items that should be displayed in the grid.
  List<Category> get categories => items;

  /// Whether the loaded category list is empty.
  bool get isEmpty => items.isEmpty;

  /// Returns a copy with the provided overrides.
  CategoriesLoaded copyWith({
    List<Category>? items,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    ParentCategoriesParams? params,
  }) => CategoriesLoaded(
    items: items ?? this.items,
    currentPage: currentPage ?? this.currentPage,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    params: params ?? this.params,
  );

  @override
  List<Object?> get props => [items, currentPage, hasMore, isLoading, params];
}
```

The cubit method that drives it:

```dart
  /// Loads the direct children of the category identified by [categoryId],
/// with pagination support.
///
/// The first page ([page] == 1) emits [CategoriesLoading] then
/// [SubCategoriesLoaded]. Subsequent pages append onto the existing
/// [SubCategoriesLoaded] state, toggling its `isLoading` flag instead of
/// discarding already-loaded items. Load-more is ignored while one is in
/// flight or when no further pages remain. Stale in-flight requests are
/// discarded via [runLatest] so only the latest request can update the state.
Future<void> loadSubCategories(CategoryChildrenParams params) async {
  final loadedState = state is SubCategoriesLoaded
          ? state as SubCategoriesLoaded
          : null;
  final isLoadingMore = params.page > 1 && loadedState != null;

  if (isLoadingMore) {
    if (loadedState.isLoading || !loadedState.hasMore) return;
    tryEmit(loadedState.copyWith(isLoading: true));
  } else {
    emit(const CategoriesLoading());
  }

  try {
    final result = await runLatest<PaginatedResult<Category>>(
      CategoriesOperation.loadSubCategories,
      _getCategoryChildrenUseCase(params),
    );

    if (result.isCanceled || isClosed) return;

    final data = result.requireValue<PaginatedResult<Category>>();
    final loaded = isLoadingMore
            ? SubCategoriesLoaded(
      items: [...loadedState.items, ...data.items],
      hasMore: data.currentPage != data.lastPage,
      currentPage: data.currentPage,
      params: params,
    )
            : SubCategoriesLoaded.paginated(data, params: params);

    tryEmit(loaded);
  } catch (error) {
    isLoadingMore
            ? tryEmit(loadedState.copyWith(isLoading: false))
            : tryEmit(CategoriesError(errorMessage: error.toString()));
  }
}
}
```

Rules:
- Detect load-more with `params.page > 1 && loadedState != null` (never page 1).
- **Guard** before a load-more emit: `if (loadedState.isLoading || !loadedState.hasMore) return;`.
- First page → `Loading` then `.paginated(result)`; next pages → `copyWith(isLoading: true)`
  then a new `Loaded` that spreads `[...loadedState.items, ...result.items]`.
- Use `tryEmit` (not `emit`) after any await, plus the `isCanceled || isClosed` guard.
- On failure while loading-more, keep the existing list: `copyWith(isLoading: false)`;
  only replace with an `Error` state on the first page.
- The `Loaded` state extends `ListPaginatedState<T>`, keeps `params`, and has `copyWith`.

### Driving pagination from the UI ([`PaginatedScrollMixin`](../../lib/core/components/scroll/paginated_scroll_mixin.dart))

The list screen is a `StatefulWidget` that mixes in `PaginatedScrollMixin`. The
mixin owns the `ScrollController`, fires `onLoadMore()` near the bottom (guarded by
`canLoadMore`), and calls `onInit()` once after dependencies are ready. Wire it to
the cubit:

- `onInit()` → kick off the first page (`cubit.fetch...(params)`).
- `canLoadMore` → `state is XLoaded && !state.isLoading && state.hasMore`.
- `onLoadMore()` → refetch with the next page, e.g.
  `state.params.copyWith(page: state.nextPage)` (or pass `page: state.nextPage`).
- Attach `scrollController` to the `ListView`, and render a trailing spinner by
  sizing the list `items.length + (isLoading ? 1 : 0)`.
- Create the cubit bare in the router (`di.get<XCubit>()`) — the page's `onInit`
  owns the initial load, so don't also `..fetch...()` at provide time.

```dart
class _SubCategoriesListPageState extends State<SubCategoriesListPage>
        with PaginatedScrollMixin<SubCategoriesListPage> {
  /// Loads the first page of subcategories when the page is initialized.
  @override
  void onInit() {
    super.onInit();
    CategoriesCubit.of(
      context,
    ).loadSubCategories(CategoryChildrenParams(categoryId: widget.category.id));
  }

  /// Whether another page of subcategories can be requested.
  ///
  /// Returns `true` only when:
  /// - the current state contains loaded data,
  /// - no request is currently running,
  /// - additional pages are available.
  @override
  bool get canLoadMore {
    final state = CategoriesCubit.of(context).state;
    return state is SubCategoriesLoaded && !state.isLoading && state.hasMore;
  }


  /// Requests the next page of subcategories.
  ///
  /// The next page number is derived from the current pagination state.
  @override
  void onLoadMore() {
    final state = CategoriesCubit.of(context).state;
    if (state is! SubCategoriesLoaded) return;
    final params = state.params.copyWith(page: state.nextPage);
    CategoriesCubit.of(context).loadSubCategories(params);
  }

// ================================
//             Build
// ================================

/// Builds the page.
///
/// Displays:
/// - the selected category header,
/// - a paginated list of subcategories,
/// - a loading indicator while fetching additional pages,
  // build(): BlocBuilder → switch on state →
  //   XLoaded(:final items, :final isLoading) => ListView.separated(
  //     controller: scrollController,
  //     itemCount: items.length + (isLoading ? 1 : 0),
  //     itemBuilder: (c, i) => i >= items.length
  //         ? const Center(child: CustomLoadingIndicator())
  //         : ItemTile(items[i]),
  //   )
}
```

### List rendering rules

- **Extract each state branch into its own widget**, never a
  `Widget _buildX(context, state)` helper method. Each `switch` arm resolves to a
  `const`-friendly `StatelessWidget` (`_XList`, `_XErrorView`, …) that receives
  what it needs via constructor — this keeps `build()` flat, lets Flutter skip
  rebuilding unchanged subtrees, and avoids passing `context` around by hand.
- **Extract the list into its own widget** (`_XList`) taking `items`,
  `isLoading`, `scrollController`, and `onRefresh` — keep `build()`'s `switch`
  a one-liner per state, not an inline `ListView`.
- **Wrap the scrollable in [`AppRefreshIndicator`](../../lib/core/components/loading/app_refresh_indicator.dart)**
  (`onRefresh` reloads page 1) so pull-to-refresh works — including over the
  empty state.
- **Handle empty explicitly**: on `items.isEmpty`, render
  [`CatalogBoardEmptyState`](../../lib/core/components/views/catalog_board_empty_state.dart)
  (icon + `LocalizationKeys.noResults`), never `SizedBox.shrink()`.
- **Guard `buildWhen`** to the states the widget renders
  (`Loaded || Loading || Error`) so unrelated emits don't rebuild the list.

### Grid variant (trailing spinner)

A `GridView` can't append a footer row, so a paginated **grid** uses a
`CustomScrollView` with a `SliverGrid` plus a conditional `SliverToBoxAdapter`
footer, and `AlwaysScrollableScrollPhysics` so refresh fires when content is
short. Keep a non-paginated fallback (shrink-wrapped `GridView`) for grids
embedded inside another scroll view (e.g. the home page), switched on whether a
`scrollController` was supplied.

```dart
CustomScrollView(
  controller: scrollController,
  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
  slivers: [
    SliverGrid(gridDelegate: _gridDelegate, delegate: SliverChildBuilderDelegate(
      (c, i) => items[i].animatedCard(index: i), childCount: items.length)),
    if (isLoading)
      const SliverToBoxAdapter(child: Center(child: CustomLoadingIndicator())),
  ],
)
```

---

## BaseBloc

Adds `debounce` and `debounceWhere` transformers over `bloc_concurrency` +
`rxdart`. Use for event-stream flows.

```dart
abstract class BaseBloc<EventType, StateType> extends Bloc<EventType, StateType> {
  BaseBloc(super.initialState);
  EventTransformer<T> debounce<T>([Duration duration = const Duration(seconds: 1)]) =>
      (events, mapper) => restartable<T>()(events.debounceTime(duration), mapper);
  EventTransformer<E> debounceWhere<E>(Duration duration, {required bool Function(E event) shouldDebounce}) { /* … */ }
  bool tryEmit(Emitter<StateType> emit, StateType state) { if (!isClosed) emit(state); return !isClosed; }
}
```

### Bloc pattern (search example)

```dart
@injectable
class SearchBloc extends BaseBloc<SearchEvent, SearchState> {
  SearchBloc(this._searchUseCase) : super(const SearchInitial()) {
    on<SearchQueryChanged>(_onQueryChanged, transformer: debounce(const Duration(milliseconds: 350)));
  }
  Future<void> _onQueryChanged(SearchQueryChanged event, Emitter<SearchState> emit) async {
    emit(const SearchLoading());
    try {
      final results = await _searchUseCase(SearchParams(query: event.query));
      tryEmit(emit, SearchLoaded(results));
    } catch (e) {
      tryEmit(emit, SearchError(e.toString()));
    }
  }
}
```

---

## State design rules

- States are `sealed` and extend `Equatable`.
- Model real conditions: Initial, Loading, Loaded, Empty (or `isEmpty` getter),
  Error.
- Error states implement `FailureState`.
- States are immutable; derive booleans via getters (`isEmpty`).

---

## Dependency Graph

```
Widget ─► Cubit/Bloc ─► UseCase ─► domain
             │
             ├─ OperationRunner.runLatest (cancellation)
             └─ emit → sealed State → Widget rebuild
```

## ASCII Diagram — cancellation with runLatest

```
loadCategories() #1 (slow)   ──runLatest(loadCategories)──► cancel none, start op#1
loadCategories() #2 (fast)   ──runLatest(loadCategories)──► cancel op#1, start op#2
op#1 completes late          ──► isCanceled == true → dropped
op#2 completes               ──► emit(CategoriesLoaded)
```

## Real-world Example

`AuthCubit` runs `login`, `register`, `logout`, and `deleteAccount` through
`runLatest` keyed by an `AuthOperation` enum, so a rapid logout during a pending
login cancels the stale login before it can emit `AuthAuthenticated`.

## Best Practices

- Default to Cubit; adopt Bloc only for transformers.
- Always route async through `runLatest` and check `isCanceled`.
- Keep Cubits thin: orchestrate use cases, don't compute business results.
- One responsibility per Cubit/Bloc.
- Provide `static of(context)`.

## Anti-patterns

- Emitting after await without a cancellation check.
- Business logic or I/O in the Cubit.
- Non-sealed or mutable states.
- Bloc where a Cubit suffices.

## Do / Don't

| Do | Don't |
|----|-------|
| `runLatest(key, future)` | `await future; emit(...)` unguarded |
| Cubit for request/response | Bloc + events for a simple fetch |
| `emit(Loading)` then guard | Emit success without `isCanceled` check |
| Inject use cases | Inject repositories |

## Bad Example

```dart
// ❌ no base class, no cancellation, repository injected, raw emit after await
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repo;
  void login(...) async { emit(Loading()); final u = await repo.login(...); emit(Authed(u)); }
}
```

## Refactoring Example

Migrate the bad Cubit: extend `BaseCubit`, inject `LoginUseCase`, wrap the call in
`runLatest`, add `if (result.isCanceled) return;`, and register with `@injectable`.

## Interview Notes

- Cubit = imperative; Bloc = event-driven with transformers.
- `runLatest` implements "latest wins" to eliminate race-y stale emits.
- Safe `emit` prevents "emit after close" exceptions.

## Performance Notes

- `runLatest` cancels stale network work, saving bandwidth and rebuilds.
- Narrow rebuilds with `BlocSelector` (see [08_presentation_layer.md](08_presentation_layer.md)).

## Security Notes

Cubits emit only user-safe messages; never place tokens or raw exceptions in state.

## Testing Notes

```dart
blocTest<CategoriesCubit, CategoriesState>(
  'emits [Loading, Loaded] on success',
  build: () => CategoriesCubit(getCategoriesUseCase: useCase),
  act: (c) => c.loadCategories(),
  expect: () => [isA<CategoriesLoading>(), isA<CategoriesLoaded>()],
);
```

## PR Checklist

- [ ] Extends `BaseCubit`/`BaseBloc`.
- [ ] Async via `runLatest` + `isCanceled` guard.
- [ ] Sealed, Equatable states; error implements `FailureState`.
- [ ] Injects use cases; `@injectable`.

## Architecture Checklist

- [ ] No I/O in Cubit/Bloc.
- [ ] One responsibility.
- [ ] Bloc only where transformers are needed.

## References

- [08_presentation_layer.md](08_presentation_layer.md) · [19_state_management.md](19_state_management.md) · [14_error_handling.md](14_error_handling.md) · [15_result_pattern.md](15_result_pattern.md)

## Decision Notes

- **DN-10** `runLatest` + `OperationResult` is the project's concurrency primitive
  (not `emit.forEach` or manual `StreamSubscription`). Cancellation is automatic on
  `close()`.

## Summary

Cubit is the default; Bloc is reserved for event-stream transformers. Both extend
project base classes offering safe emit and `runLatest` cancellation. States are
sealed, immutable, Equatable, and model the real UI lifecycle, with error states
implementing `FailureState`. Cubits orchestrate use cases and never perform I/O.
