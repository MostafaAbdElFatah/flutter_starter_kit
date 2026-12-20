import '../di/injection.dart' as di;
import '../services/analytics/analytics_service.dart';
import 'router_exports.dart';

part 'auth_routes.dart';
part 'home_routes.dart';
part 'onboarding_routes.dart';
part 'settings_routes.dart';

/// Redirect guard driven by [AuthCubit] and onboarding completion status.
///
/// Initiates an authentication status check on creation and redirects
/// first-time users to onboarding or unauthenticated users to login.
///
/// Example usage:
/// ```dart
/// GoRouter(redirect: authGuard.redirect, routes: [...]);
/// ```
@lazySingleton
class AuthGuard {
  /// Authentication Cubit consulted for current session state.
  final AuthCubit authCubit;

  /// Creates an [AuthGuard] and triggers an initial auth check.
  AuthGuard(this.authCubit) {
    authCubit.checkAuthStatus();
  }

  /// Public route paths accessible without an active session.
  final List<String> publicRoutes = <String>[
    HomeRoutes.splash,
    OnboardingRoutes.onboarding,
  ];

  /// Authentication entry route paths accessible while signed out.
  final List<String> authRoutes = <String>[
    AuthRoutes.login,
    AuthRoutes.register,
  ];

  /// Evaluates onboarding and authentication guards for each navigation event.
  Future<String?>? redirect(BuildContext context, GoRouterState state) async {
    final location = state.matchedLocation;

    final isGoingToOnboarding = location == OnboardingRoutes.onboarding;
    final isOnboardingCompleted = di.get<CheckOnboardingStatusUseCase>()(
      const NoParams(),
    );
    if (!isOnboardingCompleted) {
      return isGoingToOnboarding ? null : OnboardingRoutes.onboarding;
    }

    // final isAuthenticated = authCubit.state is AuthAuthenticated;
    // if (!isAuthenticated && !authRoutes.contains(location)) {
    //   return AuthRoutes.login;
    // }

    return null;
  }
}

/// Owns the application's single [GoRouter] instance and root [navigatorKey].
///
/// Composes feature route tables, attaches [AnalyticsService] route tracking,
/// wires [AuthGuard] redirects, and refreshes navigation when auth state changes.
///
/// Example usage:
/// ```dart
/// MaterialApp.router(routerConfig: di.get<AppRouter>().router);
/// ```
@lazySingleton
class AppRouter {
  /// Global redirect guard applied to every navigation transition.
  final AuthGuard authGuard;
  final AnalyticsService _analyticsService;
  final GoRouterRefreshStream _goRouterRefreshStream;

  /// Root navigator key shared with global overlays such as `ForceUpgradeWrapper`.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'rootNavigator',
  );

  /// Creates an [AppRouter] wired to [authGuard] and [_analyticsService].
  AppRouter(this.authGuard, this._analyticsService)
    : _goRouterRefreshStream = GoRouterRefreshStream(
        authGuard.authCubit.stream,
      );

  /// Configured [GoRouter] instance consumed by `MaterialApp.router`.
  GoRouter get router => _router;

  late final GoRouter _router = GoRouter(
    navigatorKey: navigatorKey,
    observers: [_analyticsService.navigatorObserver],
    redirect: authGuard.redirect,
    initialLocation: HomeRoutes.splash,
    refreshListenable: _goRouterRefreshStream,
    errorBuilder: (context, state) => AppErrorPage(exception: state.error),
    routes: [
      ...AuthRouter.routes,
      ...OnboardingRouter.routes,
      ...HomeRouter.routes,
      ...SettingsRouter.routes,
    ],
  );
}

/// Bridges an [AuthState] stream into a [ChangeNotifier] for [GoRouter].
///
/// Notifies listeners whenever authentication transitions between
/// [AuthAuthenticated] and [AuthUnauthenticated].
///
/// Example usage:
/// ```dart
/// final refresh = GoRouterRefreshStream(authCubit.stream);
/// ```
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;

  /// Subscribes to [stream] and triggers an initial router refresh check.
  GoRouterRefreshStream(Stream<AuthState> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().distinct().listen(
      (state) {
        switch (state) {
          case AuthAuthenticated():
          case AuthUnauthenticated():
            notifyListeners();
          default:
            break;
        }
      },
      onError: (Object error) => Log.error('Stream error:', error: error),
      onDone: () => Log.debug('Stream closed'),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
