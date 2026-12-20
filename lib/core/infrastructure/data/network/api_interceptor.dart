import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart' hide Environment;

import '../../../../features/environments_dev/data/storage/environment_config_service.dart';
import '../../../utils/app_locale.dart';
import '../storage/secure_storage_service.dart';
import 'api_endpoint.dart';

/// Dio interceptor that attaches API key, locale, base URL, and bearer token.
///
/// Reads the active [EnvironmentConfigService] configuration per request so
/// runtime environment switches take effect immediately without recreating Dio.
///
/// Example usage:
/// ```dart
/// dio.interceptors.add(apiInterceptor);
/// ```
@lazySingleton
class APIInterceptor extends Interceptor {
  final AppLocaleState _appLocaleState;
  final SecureStorageService _secureStorage;
  final EnvironmentConfigService _environmentConfigService;

  /// Creates an [APIInterceptor] wired to locale, secure storage, and env config.
  APIInterceptor({
    required this._appLocaleState,
    required this._secureStorage,
    required this._environmentConfigService,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final appConfig = _environmentConfigService.currentApiConfig;

    // Attach the active environment API key and current locale code.
    options.headers['X-Api-Key'] = appConfig.apiKey;
    options.headers['Accept-Language'] = _appLocaleState.current.languageCode;

    // Attach bearer authorization when a persisted session token exists.
    final token = await _secureStorage.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    final endpoint = options.extra['endpoint'] as APIEndpoint?;
    if (endpoint != null && endpoint.isCompositeUrl) {
      // Resolve composite endpoints against the active environment base URL.
      options.baseUrl = appConfig.baseUrl;
    }
    options.extra.remove('endpoint');
    super.onRequest(options, handler);
  }
}
