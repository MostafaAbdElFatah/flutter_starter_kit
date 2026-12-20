part of 'app_router.dart';

/// Route path constants for settings and developer environment screens.
///
/// Example usage:
/// ```dart
/// context.pushSettings();
/// ```
class SettingsRoutes {
  SettingsRoutes._();

  /// Path for the main settings screen.
  static const String settings = '/settings';

  /// Path for the developer runtime environment configuration screen.
  static const String environmentConfig = '/environment-config';
}

/// [GoRoute] definitions for settings and environment configuration.
///
/// Example usage:
/// ```dart
/// GoRouter(routes: [...SettingsRouter.routes]);
/// ```
class SettingsRouter {
  SettingsRouter._();

  /// Settings routes registered on [AppRouter].
  static List<RouteBase> routes = [
    GoRoute(
      path: SettingsRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: SettingsRoutes.environmentConfig,
      builder: (context, state) => const EnvironmentConfigPage(),
    ),
  ];
}

/// Type-safe settings navigation helpers on [GoRouter].
extension GoRouterSettingsRoutesExtension on GoRouter {
  /// Replaces the stack with the settings screen.
  void goToSettings() => go(SettingsRoutes.settings);

  /// Replaces the stack with the developer environment configuration screen.
  void goToEnvironmentConfig() => go(SettingsRoutes.environmentConfig);

  /// Pushes the settings screen onto the navigation stack.
  Future<T?> pushSettings<T>() => push<T>(SettingsRoutes.settings);

  /// Pushes the developer environment configuration screen onto the stack.
  Future<T?> pushEnvironmentConfig<T>() =>
      push<T>(SettingsRoutes.environmentConfig);
}

/// Type-safe settings navigation helpers on [BuildContext].
extension GoRouterSettingsRoutesContextExtension on BuildContext {
  /// Replaces the stack with the settings screen.
  void goToSettings() => go(SettingsRoutes.settings);

  /// Replaces the stack with the developer environment configuration screen.
  void goToEnvironmentConfig() => go(SettingsRoutes.environmentConfig);

  /// Pushes the settings screen onto the navigation stack.
  Future<T?> pushSettings<T>() => push<T>(SettingsRoutes.settings);

  /// Pushes the developer environment configuration screen onto the stack.
  Future<T?> pushEnvironmentConfig<T>() =>
      push<T>(SettingsRoutes.environmentConfig);
}
