part of 'app_router.dart';

/// Route path constants for authentication screens.
///
/// Example usage:
/// ```dart
/// context.goToLogin();
/// ```
class AuthRoutes {
  AuthRoutes._();

  /// Path for the login screen.
  static const String login = '/login';

  /// Path for the registration screen.
  static const String register = '/register';
}

/// [GoRoute] definitions for the authentication feature.
///
/// Example usage:
/// ```dart
/// GoRouter(routes: [...AuthRouter.routes]);
/// ```
class AuthRouter {
  AuthRouter._();

  /// Authentication routes registered on [AppRouter].
  static List<RouteBase> routes = [
    GoRoute(
      path: AuthRoutes.login,
      builder: (context, state) => BlocProvider(
        create: (_) => di.get<AuthCubit>(),
        child: const LoginPage(),
      ),
    ),
    GoRoute(
      path: AuthRoutes.register,
      builder: (context, state) => BlocProvider(
        create: (_) => di.get<AuthCubit>(),
        child: const RegisterPage(),
      ),
    ),
  ];
}

/// Type-safe authentication navigation helpers on [GoRouter].
extension GoRouterAuthRoutesExtension on GoRouter {
  /// Replaces the stack with the login screen.
  void goToLogin() => go(AuthRoutes.login);

  /// Replaces the stack with the registration screen.
  void goToRegister() => go(AuthRoutes.register);

  /// Pushes the login screen onto the navigation stack.
  Future<T?> pushLogin<T>() => push<T>(AuthRoutes.login);

  /// Pushes the registration screen onto the navigation stack.
  Future<T?> pushRegister<T>() => push<T>(AuthRoutes.register);
}

/// Type-safe authentication navigation helpers on [BuildContext].
extension GoRouterAuthRoutesContextExtension on BuildContext {
  /// Replaces the stack with the login screen.
  void goToLogin() => go(AuthRoutes.login);

  /// Replaces the stack with the registration screen.
  void goToRegister() => go(AuthRoutes.register);

  /// Pushes the login screen onto the navigation stack.
  Future<T?> pushLogin<T>() => push<T>(AuthRoutes.login);

  /// Pushes the registration screen onto the navigation stack.
  Future<T?> pushRegister<T>() => push<T>(AuthRoutes.register);
}
