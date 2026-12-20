part of 'app_router.dart';

/// Route path constants for the onboarding flow.
///
/// Example usage:
/// ```dart
/// context.goToOnboarding();
/// ```
class OnboardingRoutes {
  OnboardingRoutes._();

  /// Path for the onboarding walkthrough screen.
  static const String onboarding = '/onboarding';
}

/// [GoRoute] definitions for the onboarding feature.
///
/// Example usage:
/// ```dart
/// GoRouter(routes: [...OnboardingRouter.routes]);
/// ```
class OnboardingRouter {
  OnboardingRouter._();

  /// Onboarding routes registered on [AppRouter].
  static List<RouteBase> routes = [
    GoRoute(
      path: OnboardingRoutes.onboarding,
      builder: (context, state) => BlocProvider(
        create: (_) => di.get<OnboardingCubit>(),
        child: OnboardingPage(),
      ),
    ),
  ];
}

/// Type-safe onboarding navigation helpers on [GoRouter].
extension GoRouterOnboardingRoutesExtension on GoRouter {
  /// Replaces the stack with the onboarding screen.
  void goToOnboarding() => go(OnboardingRoutes.onboarding);
}

/// Type-safe onboarding navigation helpers on [BuildContext].
extension GoRouterOnboardingRoutesContextExtension on BuildContext {
  /// Replaces the stack with the onboarding screen.
  void goToOnboarding() => go(OnboardingRoutes.onboarding);
}
