import 'package:dio/dio.dart';

import 'api_cache_config.dart';

/// Pins the client-side freshness window on cacheable responses.
///
/// The backend sends no usable caching directives (a stock Laravel API answers
/// with `Cache-Control: no-cache, private`), so the cache interceptor has
/// nothing to compute freshness from and would refuse to store anything. This
/// interceptor rewrites `Cache-Control` with the TTL resolved for the endpoint
/// *before* the cache interceptor sees the response, which turns the tier into
/// a real fixed lifetime measured from the moment the response was received.
///
/// Registration order matters: Dio runs response interceptors in the order they
/// were added, so this must be registered **before** `DioCacheInterceptor`.
class CacheTtlInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final request = response.requestOptions;

    // Mutations are never cached; leave their headers untouched.
    if (request.method.toUpperCase() != 'GET') {
      handler.next(response);
      return;
    }

    // An explicit null means the endpoint opted out. An absent key means the
    // request carries no endpoint opinion, so the global default applies.
    final ttl = request.extra.containsKey(kCacheTtlExtraKey)
        ? request.extra[kCacheTtlExtraKey] as Duration?
        : kDefaultCacheTtl;

    if (ttl != null) {
      response.headers.set(kCacheControlHeader, 'max-age=${ttl.inSeconds}');
    }

    handler.next(response);
  }
}
