part of 'app_router.dart';

/// Route path constants for splash and home screens.
///
/// Example usage:
/// ```dart
/// context.goToHome();
/// ```
class HomeRoutes {
  HomeRoutes._();

  /// Root path rendering the splash screen.
  static const String splash = '/';

  /// Path for the main home screen.
  static const String home = '/home';
}

/// [GoRoute] definitions for splash and home screens.
///
/// Example usage:
/// ```dart
/// GoRouter(routes: [...HomeRouter.routes]);
/// ```
class HomeRouter {
  HomeRouter._();

  /// Splash and home routes registered on [AppRouter].
  static List<RouteBase> routes = [
    GoRoute(
      path: HomeRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: HomeRoutes.home,
      builder: (context, state) => const HomePage(),
    ),
  ];
}

/// Type-safe home navigation helpers on [GoRouter].
extension GoRouterHomeRoutesX on GoRouter {
  /// Replaces the stack with the splash screen.
  void goToSplash() => go(HomeRoutes.splash);

  /// Replaces the stack with the home screen.
  void goToHome() => go(HomeRoutes.home);
}

/// Type-safe home navigation helpers on [BuildContext].
extension GoRouterHomeRoutesContextX on BuildContext {
  /// Replaces the stack with the splash screen.
  void goToSplash() => go(HomeRoutes.splash);

  /// Replaces the stack with the home screen.
  void goToHome() => go(HomeRoutes.home);
}
