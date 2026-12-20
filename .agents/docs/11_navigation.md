# 11 — Navigation

> Declarative routing with `go_router`: centralized routes, per-feature `part`
> files, route-constant classes, typed navigation extensions, and an auth guard.

---

## Introduction

All navigation flows through `core/router`. Routes are declared once, grouped by
feature into `part` files of `app_router.dart`, exposed as `RouteBase` lists, and
navigated via typed `GoRouter` extensions. Pages receive their Cubit through a
`BlocProvider` created in the route builder. Ad hoc `Navigator.push` is forbidden.

---

## Theory

Declarative routing describes the app as a route table plus a redirect function.
`go_router` resolves a location to a page, applies guards (redirects), and rebuilds
on a `refreshListenable`. Centralizing this makes deep links, auth gating, and
navigation refactors tractable.

---

## Architecture

```
core/router/
├── app_router.dart          # AppRouter (@lazySingleton), AuthGuard, GoRouterRefreshStream
│                            # part 'auth_routes.dart'; part 'home_routes.dart'; ...
├── auth_routes.dart         # part: AuthRoutes (paths) + AuthRouter (routes) + GoRouter ext
├── home_routes.dart         # part
├── categories_routes.dart   # part
├── settings_routes.dart     # part
├── onboarding_routes.dart   # part
└── router_exports.dart      # barrel of common router imports
```

---

## Responsibilities

| Artifact | Responsibility |
|----------|----------------|
| `AppRouter` | Builds the single `GoRouter`, aggregates feature route lists, wires redirect + refresh. |
| `AuthGuard` | Holds `AuthCubit`, exposes `redirect`, defines public/auth route sets. |
| `GoRouterRefreshStream` | Bridges `AuthCubit.stream` to `GoRouter` refresh. |
| `<Feature>Routes` | Path constants (type-safe). |
| `<Feature>Router` | `List<RouteBase>` with `BlocProvider`-wrapped builders. |
| `GoRouter` extensions | Typed navigation verbs (`goToLogin`, `pushRegister`). |

---

## Route constants + router list (real)

```dart
part of 'app_router.dart';

class AuthRoutes {
  AuthRoutes._();
  static const login = '/login';
  static const register = '/register';
}

class AuthRouter {
  AuthRouter._();
  static List<RouteBase> routes = [
    GoRoute(path: AuthRoutes.login,    builder: (c, s) => BlocProvider.value(value: di.get<AuthCubit>(), child: const LoginPage())),
    GoRoute(path: AuthRoutes.register, builder: (c, s) => BlocProvider.value(value: di.get<AuthCubit>(), child: const RegisterPage())),
  ];
}

extension GoRouterAuthRoutesExtension on GoRouter {
  void goToLogin() => go(AuthRoutes.login);
  void goToRegister() => go(AuthRoutes.register);
  void pushLogin() => push(AuthRoutes.login);
  void pushRegister() => push(AuthRoutes.register);
}
```

---

## Root router assembly (real)

```dart
@lazySingleton
class AppRouter {
  final AuthGuard authGuard;
  final GoRouterRefreshStream _goRouterRefreshStream;
  AppRouter(this.authGuard) : _goRouterRefreshStream = GoRouterRefreshStream(authGuard.authCubit.stream);
  GoRouter get router => _router;

  late final GoRouter _router = GoRouter(
    redirect: authGuard.redirect,
    initialLocation: HomeRoutes.main,
    refreshListenable: _goRouterRefreshStream,
    errorBuilder: (context, state) => AppErrorPage(exception: state.error),
    routes: [
      ...AuthRouter.routes,
      ...OnboardingRouter.routes,
      ...HomeRouter.routes,
      ...CategoriesRouter.routes,
      ...SettingsRouter.routes,
    ],
  );
}
```

The router is consumed once in `app.dart`:

```dart
MaterialApp.router(routerConfig: di.get<AppRouter>().router, /* … */);
```

---

## Auth guard + refresh (real)

```dart
@lazySingleton
class AuthGuard {
  final AuthCubit authCubit;
  AuthGuard(this.authCubit) { authCubit.checkAuthStatus(); }
  final publicRoutes = <String>[OnboardingRoutes.onboarding];
  final authRoutes = <String>[AuthRoutes.login, AuthRoutes.register];
  Future<String?>? redirect(BuildContext context, GoRouterState state) async {
    // Gate onboarding/auth here; return a path to redirect, or null to allow.
    return null;
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<AuthState> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().distinct().listen((state) {
      switch (state) {
        case AuthAuthenticated():
        case AuthUnauthenticated():
          notifyListeners();
        default: break;
      }
    });
  }
  late final StreamSubscription _subscription;
  @override void dispose() { _subscription.cancel(); super.dispose(); }
}
```

When auth state flips, the router re-evaluates `redirect` automatically.

---

## Passing parameters

Use `GoRoute` path params or `extra` for objects (entities). Never pass DTOs.

```dart
GoRoute(
  path: '${CategoriesRoutes.subCategories}/:categoryId',
  builder: (c, s) => SubCategoriesListPage(categoryId: s.pathParameters['categoryId']!),
);
// navigate
context.push('${CategoriesRoutes.subCategories}/$id');
```

---

## Dependency Graph

```
app.dart ─► di.get<AppRouter>().router
AppRouter ─► AuthGuard ─► AuthCubit(stream) ─► GoRouterRefreshStream
AppRouter.routes ─► <Feature>Router.routes ─► GoRoute(builder: BlocProvider(di.get<Cubit>()))
```

## ASCII Diagram — navigation flow

```
[widget] context.goToLogin()  (GoRouter extension)
   → GoRouter.go('/login')
   → redirect(authGuard) → allow/redirect
   → AuthRouter builder → BlocProvider(di.get<AuthCubit>()) → LoginPage
Auth state change → AuthCubit.stream → GoRouterRefreshStream.notifyListeners()
   → GoRouter re-runs redirect
```

## Real-world Example

`initialLocation: HomeRoutes.main` boots users into the main shell; `AuthGuard`
kicks off `checkAuthStatus()` at construction so the first redirect has accurate
auth state, and `GoRouterRefreshStream` keeps redirects live as the user logs in or
out.

## Best Practices

- One route-constants class + one router-list class + one extension per feature, in
  a `part` file.
- Create the Cubit inside the route builder (`BlocProvider(create: di.get<...>())`).
- Navigate via typed extensions, not string literals at call sites.
- Centralize error routing with `errorBuilder → AppErrorPage`.

## Anti-patterns

- `Navigator.push(MaterialPageRoute(...))` in a widget.
- Hardcoded path strings scattered across features.
- Creating Cubits inside pages instead of route builders.
- Passing models/DTOs via `extra`.

## Do / Don't

| Do | Don't |
|----|-------|
| `context.goToLogin()` | `Navigator.pushNamed(context, '/login')` |
| `di.get<Cubit>()` in builder | `BlocProvider` inside the page |
| `part 'x_routes.dart'` | One giant route file |
| Pass entities via `extra` | Pass DTOs |

## Bad Example

```dart
// ❌ ad hoc navigation + manual page construction + no DI-provided Cubit
Navigator.of(context).push(MaterialPageRoute(builder: (_) => LoginPage()));
```

## Refactoring Example

Replace scattered `Navigator` calls with a feature router: add `XRoutes`
constants, `XRouter.routes`, and `GoRouterXExtension`, register in `AppRouter`, and
swap call sites to `context.goToX()`.

## Interview Notes

- `refreshListenable` + a `ChangeNotifier` over the auth stream = reactive guards.
- Route builders are the composition root for feature Cubits.

## Performance Notes

- Route-level `BlocProvider` scopes Cubit lifetime to the page.
- Prefer `go` (replace) vs `push` (stack) deliberately to control memory.

## Security Notes

Guards enforce auth/onboarding gating centrally; protected routes cannot be reached
by deep link without passing `redirect`.

## Testing Notes

- Test `redirect` logic with fabricated `GoRouterState` and auth states.
- Widget-test navigation by pumping a `MaterialApp.router` with a test `GoRouter`.

## PR Checklist

- [ ] New routes added as a feature `part` file and registered in `AppRouter`.
- [ ] Typed extension added; no literal paths at call sites.
- [ ] Cubit created in route builder via DI.
- [ ] Guards updated if the route needs auth/onboarding gating.

## Architecture Checklist

- [ ] No `Navigator.push` in features.
- [ ] Path constants centralized.
- [ ] `errorBuilder` covers unknown routes.

## References

- [08_presentation_layer.md](08_presentation_layer.md) · [12_dependency_injection.md](12_dependency_injection.md)

## Decision Notes

- **DN-11** Routes are `part` files of a single `app_router.dart` so `AppRouter`
  can aggregate them while keeping feature route code separated. Cubits are created
  in route builders (not pages) to keep pages DI-agnostic.

## Summary

Navigation is centralized in `core/router` on `go_router`. Each feature contributes
a `part` file with path constants, a `RouteBase` list (builders wrap pages in
DI-provided `BlocProvider`s), and typed `GoRouter` extensions. `AppRouter`
aggregates them and wires an `AuthGuard` redirect plus a `GoRouterRefreshStream`
over the auth stream. Navigate with typed verbs; never with raw `Navigator`.
