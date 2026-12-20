part of 'app_router.dart';

/// Route path constants for type-safe navigation
class SettingsRoutes {
  SettingsRoutes._();

  // Settings
  static const settings = '/settings';
}

class SettingsRouter {
  SettingsRouter._();

  static List<RouteBase> routes = [
    // Settings
    GoRoute(
      path: SettingsRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),

  ];
}

extension GoRouterSettingsRoutesExtension on GoRouter {
  // Settings Navigation
  void goToSettings() => go(SettingsRoutes.settings);

  // Push methods (preserves navigation stack)
  void pushSettings() => push(SettingsRoutes.settings);
}