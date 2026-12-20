# 19 — State Management

> The complete state model: what state is, where it lives, how it flows, and the
> lifecycle contract for Cubits/Blocs. Complements [10_bloc_guidelines.md](10_bloc_guidelines.md)
> (the how) with the conceptual model (the why and the rules).

---

## Introduction

State management defines the single source of truth for UI. SaudiGuide holds
mutable UI state in Cubits/Blocs built on project base classes, exposes it as sealed
immutable state classes, and drives all mutations through use cases. Widgets are
pure consumers.

---

## Theory

UI is `render(state)`. A user action is `intent → Cubit → useCase → newState`.
Because state is immutable and sealed, rendering is exhaustive and deterministic;
because mutations flow through use cases, business logic stays out of the UI. This
is unidirectional data flow.

---

## Architecture — layers of state

| Kind | Where | Tool |
|------|-------|------|
| Business/UI state (screen lifecycle) | Cubit/Bloc | `flutter_bloc` + `BaseCubit`/`BaseBloc` |
| Ephemeral local UI state (animations, controllers) | `StatefulWidget` | `setState` (UI-only, never business) |
| App-wide config/locale | DI singletons | `AppConfig`, `AppLocaleState` |
| Navigation state | `go_router` | `AppRouter` + guards |
| Persistent state | Storage services | Hive / secure storage |

Business state = Cubit. `setState` is allowed **only** for pure-UI concerns
(e.g. a toggling animation), never for data.

---

## The state lifecycle contract

Sealed states model real conditions in a fixed order:

```
Initial ─► Loading ─► Loaded ─► (Empty)
                   └─► Error (implements FailureState)
```

```dart
sealed class CategoriesState extends Equatable { const CategoriesState(); }
final class CategoriesInitial extends CategoriesState { ... }
final class CategoriesLoading extends CategoriesState { ... }
final class CategoriesLoaded  extends CategoriesState { final List<Category> categories; bool get isEmpty => categories.isEmpty; ... }
final class CategoriesError   extends CategoriesState implements FailureState { final String errorMessage; ... }
```

Every screen that loads data implements at least Initial/Loading/Loaded/Error.
Empty is a `Loaded` with `isEmpty`, or a dedicated `Empty` variant.

---

## Unidirectional flow

```
[Intent] context.read<Cubit>().load()
   │
   ▼
[Cubit] emit(Loading) → runLatest(key, useCase(params))
   │                        │
   │                        ├─ canceled → return (no emit)
   │                        └─ value    → emit(Loaded)
   │                        catch       → emit(Error)
   ▼
[State] sealed, immutable, Equatable
   │
   ▼
[Render] BlocBuilder/BlocSelector → widgets
[Effects] BlocListener/buildErrorListener → navigate/dialog
```

---

## Cancellation & concurrency

`runLatest(key, future)` enforces "latest wins" per operation key and auto-cancels
on `close()`. Bloc adds transformers (`debounce`, `restartable`, `droppable`) for
event streams. Choose:

- **Cubit + runLatest** for request/response (default).
- **Bloc + transformers** for continuous input (search, infinite scroll).

---

## Shared paginated state

`ListPaginatedState<T>` standardizes list screens:

```dart
abstract class ListPaginatedState<T> extends Equatable {
  final List<T> items; final int currentPage; final bool hasMore; final bool isLoading;
  const ListPaginatedState({required this.items, required this.currentPage, required this.hasMore, this.isLoading = false});
  ListPaginatedState.paginated(PaginatedResult<T> result, {this.isLoading = false})
      : items = result.items, currentPage = result.currentPage, hasMore = result.currentPage != result.totalPages;
  int get nextPage => currentPage + 1;
}
```

Combine with `PaginationParams`/`PaginatedResult` from `core/infrastructure/domain`.

---

## Cubit lifetime & provisioning

- Cubits are `@injectable` (factory) and created in **route builders**
  (`BlocProvider(create: di.get<Cubit>())`), so lifetime is scoped to the page.
- The base cancels in-flight operations on `close()`, preventing leaks and stale
  emits.
- Cross-page shared state (e.g. auth) uses a Cubit whose stream the router listens
  to (`GoRouterRefreshStream`).

---

## Dependency Graph

```
Widget ──intent──► Cubit(@injectable) ──► UseCase ──► domain
Widget ◄──state──── Cubit (sealed, Equatable)
Router ──creates──► BlocProvider(di.get<Cubit>())
Router ──listens──► AuthCubit.stream (refresh)
```

## ASCII Diagram — auth as cross-cutting state

```
AuthCubit (created for login/register pages + guard)
  stream ─► GoRouterRefreshStream ─► GoRouter.refresh ─► redirect re-evaluated
  emit(AuthAuthenticated) ─► navigate to Home
  emit(AuthUnauthenticated) ─► navigate to Login
```

## Real-world Example

`AuthGuard` constructs with `AuthCubit` and calls `checkAuthStatus()` immediately;
the Cubit emits `AuthAuthenticated`/`AuthUnauthenticated`; the router's refresh
stream reacts and redirects. Auth is app-wide state expressed through one Cubit.

## Best Practices

- Model the full lifecycle with sealed states.
- Drive every mutation through a use case via `runLatest`.
- Keep `setState` for pure UI only.
- Scope Cubit lifetime to routes.
- Derive booleans (`isEmpty`, `hasMore`) via getters, not extra states.

## Anti-patterns

- Business data in `setState`.
- Mutable state fields.
- Emitting without a cancellation guard.
- Global mutable singletons for feature state.

## Do / Don't

| Do | Don't |
|----|-------|
| Sealed, immutable states | Mutable `State` objects |
| `runLatest` + guard | Unguarded `await`+emit |
| `@injectable` Cubit per route | Singleton Cubit holding page state |
| `setState` for animations only | `setState` for fetched data |

## Bad Example

```dart
// ❌ business state via setState + mutable field
class _State extends State<Page> {
  List<Category> cats = [];
  void load() async { cats = await api(); setState(() {}); }
}
```

## Refactoring Example

Introduce `CategoriesCubit` with sealed `CategoriesState`, move `load()` logic into
`loadCategories()` (using `GetCategoriesUseCase` + `runLatest`), and render with
`BlocBuilder`.

## Interview Notes

- Unidirectional flow: intent → cubit → state → render.
- Sealed states make rendering exhaustive and safe.
- `runLatest` + auto-cancel-on-close solves the two classic Bloc bugs (stale emit,
  emit-after-close).

## Performance Notes

- `BlocSelector` narrows rebuilds; Equatable prevents redundant emits.
- Cancellation avoids wasted work and janky updates.
- Pagination avoids loading whole datasets.

## Security Notes

State carries only user-safe data; tokens live in storage, not in state.

## Testing Notes

- Use `bloc_test` to assert emitted sequences.
- Test cancellation by issuing rapid intents and asserting only the latest result
  is emitted.

## PR Checklist

- [ ] Sealed, immutable, Equatable states covering the lifecycle.
- [ ] Mutations via use cases + `runLatest`.
- [ ] Error state implements `FailureState`.
- [ ] Cubit `@injectable`, provided at route.

## Architecture Checklist

- [ ] No business logic/I/O in widgets.
- [ ] `setState` only for pure UI.
- [ ] Pagination uses shared base state.

## References

- [10_bloc_guidelines.md](10_bloc_guidelines.md) · [08_presentation_layer.md](08_presentation_layer.md) · [11_navigation.md](11_navigation.md) · [15_result_pattern.md](15_result_pattern.md)

## Decision Notes

- **DN-19** Auth is modeled as one Cubit whose stream the router observes, rather
  than a global state container, keeping state within the Bloc paradigm.

## Summary

State is unidirectional: intents flow into Cubits/Blocs that drive use cases and
emit sealed, immutable, Equatable states covering Initial/Loading/Loaded/Empty/Error.
`runLatest` handles cancellation; base classes handle safe emit and cleanup;
`setState` is reserved for pure UI. Cubits are route-scoped factories; cross-cutting
state (auth) flows through a Cubit stream the router reacts to.
