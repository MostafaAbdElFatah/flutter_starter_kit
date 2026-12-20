import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'api_cache_config.dart';
import 'api_interceptor.dart';
import 'cache_ttl_interceptor.dart';

/// Injectable module that builds the shared [Dio] client.
///
/// Wires the interceptor stack in the required order: auth (sets base URL and
/// headers) → TTL stamping → response cache → a debug-only pretty logger.
@module
abstract class NetworkModule {
  /// Provides the app-wide [Dio] singleton with timeouts, JSON headers and the
  /// ordered interceptor chain.
  @lazySingleton
  Dio dio(APIInterceptor interceptor) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: <String, dynamic>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // 🔐 Add AuthInterceptor (sets baseUrl + auth headers first)
    dio.interceptors.add(interceptor);

    // ⏱️ Stamp the endpoint's TTL onto the response as `Cache-Control`.
    // Must stay ahead of DioCacheInterceptor: Dio runs response interceptors in
    // registration order, and the header has to be in place before the cache
    // interceptor decides what to store and for how long.
    dio.interceptors.add(CacheTtlInterceptor());

    // 🗄️ Add response cache (runs after baseUrl is resolved so the cache key
    // is built from the full URL). GET responses are cached for the TTL of
    // their APIEndpoint.cache tier; endpoints opt out via EndpointCache.noCache.
    dio.interceptors.add(DioCacheInterceptor(options: defaultCacheOptions));

    // 🪵 Add logger only in debug mode
    if (!kReleaseMode) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
        ),
      );
    }

    return dio;
  }
}
