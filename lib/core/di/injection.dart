import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:injectable/injectable.dart';

import '../../features/environments_dev/data/storage/environment_config_service.dart';
import '../common/dialog_guard.dart';
import '../infrastructure/data/storage/storage_service.dart';
import '../services/analytics/analytics_service.dart';
import '../services/upgrader/app_upgrader_service.dart';
import '../utils/app_locale.dart';
import 'injection.config.dart';

/// Initializes Hive local storage and registers all compile-time DI bindings.
///
/// Example usage:
/// ```dart
/// await configureDependencies();
/// ```
@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<GetIt> configureDependencies() async {
  await Hive.initFlutter();
  return _getIt.init();
}

/// Global service locator instance for dependency injection.
final _getIt = GetIt.instance;

/// Top-level convenience function for resolving dependencies from the locator.
///
/// Example usage:
/// ```dart
/// final myService = get<MyService>();
/// ```
T get<T extends Object>() => _getIt<T>();

/// Returns whether a dependency of type [T] is currently registered.
bool isRegistered<T extends Object>() => _getIt.isRegistered<T>();

/// Global accessor for [DialogGuard] used across the app.
DialogGuard get dialogGuard => _getIt<DialogGuard>();

/// Global accessor for the application's [AppLocaleState].
AppLocaleState get appLocaleState => _getIt<AppLocaleState>();

/// Global accessor for the application's [EnvironmentConfigService].
EnvironmentConfigService get environmentConfigService =>
    _getIt<EnvironmentConfigService>();

/// Global accessor for the unified [AnalyticsService] (Firebase + TikTok).
AnalyticsService get analyticsService => _getIt<AnalyticsService>();

/// Global accessor for [AppUpgraderService] managing mandatory store updates.
AppUpgraderService get appUpgraderService => _getIt<AppUpgraderService>();

/// Module for registering third-party dependencies that `injectable` cannot
/// construct on its own.
@module
abstract class InjectionModule {
  /// Provides the default disk-backed [StorageService] via [DiskCacheService].
  @lazySingleton
  StorageService storageService(DiskCacheService diskCacheService) =>
      diskCacheService;

  /// Provides a lazy singleton instance of [Connectivity].
  @lazySingleton
  Connectivity get connectivity => Connectivity();

  /// Provides a lazy singleton instance of [DeviceInfoPlugin].
  @lazySingleton
  DeviceInfoPlugin get deviceInfoPlugin => DeviceInfoPlugin();

  /// Provides a lazy singleton instance of [FlutterSecureStorage].
  @lazySingleton
  FlutterSecureStorage get flutterSecureStorage => const FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    mOptions: MacOsOptions(accessibility: KeychainAccessibility.first_unlock),
  );
}
