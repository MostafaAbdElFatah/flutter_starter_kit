# 08 — Presentation Layer

> Pages, widgets, Cubits/Blocs, and UI states. The layer users see and touch —
> and the one most likely to accumulate architecture violations if undisciplined.

---

## Introduction

The presentation layer renders state and dispatches user intents. It consumes the
domain through use cases (never repositories), holds mutable UI state in Cubits
(default) or Blocs, and displays typed states via `flutter_bloc` widgets. It must
contain **no** business logic, networking, JSON, or Firebase calls.

---

## Theory

Presentation is a pure function of state plus a source of intents. Given a state,
the widget tree is deterministic; given a user action, the Cubit produces a new
state. Keeping side effects (I/O) out of `build` and out of widgets makes the UI
predictable, testable, and cheap to rebuild.

---

## Architecture

```
presentation/
├── cubit/  (or bloc/)
│   ├── <feature>_cubit.dart     # BaseCubit<State>; calls use cases via runLatest
│   └── <feature>_state.dart     # sealed State (Initial/Loading/Loaded/Empty/Error)
├── pages/                        # route targets; wrapped in BlocProvider by router
└── widgets/                      # feature-scoped widgets
```

Base support: `core/infrastructure/presentation/{cubits/base_cubit.dart,
blocs/base_bloc.dart, states/{failure_state.dart, list_paginated_state.dart}}`.

---

## Responsibilities

| Artifact | Owns | Forbidden |
|----------|------|-----------|
| Page | Composition, `BlocProvider` scope, listeners | Business logic, I/O |
| Widget | Rendering, local UI state (animation controllers) | Networking, repositories |
| Cubit/Bloc | State orchestration via use cases | Dio, Hive, Firebase, JSON |
| State | Represent real UI conditions | Mutable fields, logic |

---

## State design

States are **sealed** classes extending `Equatable`. Model the real lifecycle:
`Initial → Loading → Loaded → (Empty) → Error`. The error state implements
`FailureState` so shared listeners can render it.

```dart
sealed class CategoriesState extends Equatable {
  const CategoriesState();
}
final class CategoriesInitial extends CategoriesState { const CategoriesInitial(); @override List<Object?> get props => const []; }
final class CategoriesLoading extends CategoriesState { const CategoriesLoading(); @override List<Object?> get props => const []; }
final class CategoriesLoaded extends CategoriesState {
  final List<Category> categories;
  const CategoriesLoaded({required this.categories});
  bool get isEmpty => categories.isEmpty;
  @override List<Object?> get props => [categories];
}
final class CategoriesError extends CategoriesState implements FailureState {
  @override final String errorMessage;
  const CategoriesError({required this.errorMessage});
  @override List<Object?> get props => [errorMessage];
}
```

---

## Cubit

Extends `BaseCubit<State>`, exposes a `static of(context)`, calls use cases through
`runLatest` (cancellation-safe), and emits sealed states. `emit` after close is
suppressed by the base.

```dart
@injectable
class AuthCubit extends BaseCubit<AuthState> {
  AuthCubit({required LoginUseCase loginUseCase, /* … */}) : _loginUseCase = loginUseCase, super(const AuthInitial());
  static AuthCubit of(BuildContext context, {bool listen = false}) => BaseCubit.of(context, listen: listen);

  void login({required String email, required String password}) async {
    try {
      emit(const AuthLoading());
      final result = await runLatest<User>(AuthOperation.login, _loginUseCase(LoginCredentials(email: email, password: password)));
      if (result.isCanceled) return;
      emit(AuthAuthenticated(result.requireValue<User>()));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
```

---

## Page

A page is a route target. The **router** wraps it in a `BlocProvider` that resolves
the Cubit from DI. The page composes widgets and installs listeners.

```dart
// Router side (core/router/auth_routes.dart)
GoRoute(
  path: AuthRoutes.login,
  builder: (context, state) => BlocProvider.value(
    value: di.get<AuthCubit>(),
    child: const LoginPage(),
  ),
),
```

```dart
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        buildErrorListener<AuthCubit, AuthState>(), // shows failure dialog on FailureState
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (p, c) => c is AuthAuthenticated,
          listener: (context, _) => context.go(HomeRoutes.main),
        ),
      ],
      child: Scaffold(
        body: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) => LoginForm(isLoading: state is AuthLoading),
        ),
      ),
    );
  }
}
```

---

## Reading state & dispatching intents

- **Rebuild on state:** `BlocBuilder` for full state; `BlocSelector` to rebuild on
  a single derived value.
- **Side effects (navigation, dialogs, snackbars):** `BlocListener`.
- **Dispatch:** `context.read<AuthCubit>().login(...)` or `AuthCubit.of(context).login(...)`.

```dart
BlocSelector<CategoriesCubit, CategoriesState, bool>(
  selector: (s) => s is CategoriesLoading,
  builder: (context, isLoading) => isLoading ? const CategoriesShimmer() : const CategoriesGrid(),
);
```

---

## Error presentation

`FailureState` + `buildErrorListener` centralize error UI. Any state implementing
`FailureState` triggers `context.openFailureDialog(errorMessage)`.

```dart
abstract class FailureState { String get errorMessage; }

BlocListener<B, S> buildErrorListener<B extends StateStreamable<S>, S>({...}) =>
    BlocListener<B, S>(
      listener: (context, state) {
        if (state is FailureState) context.openFailureDialog(state.errorMessage);
      },
    );
```

---

## Dependency Graph

```
Page ─► BlocProvider(di.get<Cubit>()) ─► Cubit ─► UseCase ─► domain
  │                                        ▲
  ├─ BlocBuilder / BlocSelector (read) ────┘
  └─ BlocListener / buildErrorListener (side effects)
Widgets ─► read state only via context
```

## ASCII Diagram — intent → render

```
[user taps Login]
   → context.read<AuthCubit>().login(email, password)
      → emit(AuthLoading)             → BlocBuilder shows spinner
      → useCase → repo → api
      → emit(AuthAuthenticated(user)) → BlocListener navigates home
        or emit(AuthError(msg))       → buildErrorListener shows dialog
```

## Real-world Example

`GoRouterRefreshStream` subscribes to `AuthCubit.stream` and refreshes the router
on `AuthAuthenticated`/`AuthUnauthenticated`, so auth-driven redirects happen
declaratively without imperative navigation from the Cubit.

## Best Practices

- Keep `build` pure and free of side effects.
- Extract widgets to narrow rebuild scope; keep widget files < 150 lines.
- Use `const` constructors aggressively.
- Route navigation through go_router extensions, never raw `Navigator`.
- Localize all user-facing strings (`LocalizationKeys.x.tr()`).

## Anti-patterns

- `setState` for business state.
- Networking or repository calls in a widget/Cubit.
- `BlocBuilder` at the top of a big tree causing wide rebuilds.
- Hardcoded strings/colors/routes.

## Do / Don't

| Do | Don't |
|----|-------|
| `context.read<Cubit>().intent()` | `Dio()` in `onPressed` |
| `BlocSelector` for one value | `BlocBuilder` rebuilding everything |
| `buildErrorListener` | Ad hoc error dialogs per screen |
| `pages/` route targets | `screens/` |

## Bad Example

```dart
// ❌ business logic + I/O + local mutable state in a widget
class _State extends State<ProfilePage> {
  User? user;
  void initState() { Dio().get('/me').then((r) => setState(() => user = User(...))); }
}
```

## Refactoring Example

Move the fetch into `ProfileCubit.load()` (calling `GetProfileUseCase`), replace
`setState` with sealed states, and render with `BlocBuilder`.

## Interview Notes

- Presentation = f(state) + intents; side effects live in listeners, not `build`.
- `BlocSelector` is the primary rebuild-scoping tool.

## Performance Notes

- Prefer `BlocSelector`/`const`/widget extraction to limit rebuilds.
- Offload nothing heavy to `build`; the data layer already isolates parsing.

## Security Notes

Presentation shows only user-safe messages derived from `Failure`. It never logs or
renders tokens or raw exceptions.

## Testing Notes

- Widget-test pages by pumping a `BlocProvider` with a mocked Cubit.
- Assert widgets react to each state (loading/loaded/empty/error).

## PR Checklist

- [ ] No I/O/JSON/Firebase in presentation.
- [ ] States sealed + Equatable; error implements `FailureState`.
- [ ] Cubit takes use cases; provided via router.
- [ ] Strings/routes/colors centralized.

## Architecture Checklist

- [ ] `build` pure.
- [ ] Rebuild scope minimized.
- [ ] Navigation via go_router extensions.

## References

- [10_bloc_guidelines.md](10_bloc_guidelines.md) · [18_widget_guidelines.md](18_widget_guidelines.md) · [19_state_management.md](19_state_management.md) · [11_navigation.md](11_navigation.md)

## Decision Notes

- **DN-08** Cubits expose `static of(context)`; error states implement
  `FailureState`; the router (not the page) owns `BlocProvider` creation so pages
  stay DI-agnostic.

## Summary

Presentation renders sealed states and dispatches intents into Cubits that call use
cases. Pages are route targets wrapped in router-provided `BlocProvider`s; widgets
render only; errors are surfaced uniformly through `FailureState` +
`buildErrorListener`. No business logic, I/O, or serialization ever lives here.
