import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

/// Default time-to-live for cached GET responses.
///
/// Applied to every GET that does not declare a more specific tier via
/// `APIEndpoint.cache`. One minute keeps lists responsive while navigating
/// back and forth without hiding server-side changes for long.
const Duration kDefaultCacheTtl = Duration(minutes: 1);

/// How long an untouched entry keeps occupying memory.
///
/// This is an *eviction* bound, not a freshness window. Whether a cached body
/// may still be served is decided by the TTL stamped on the response (see
/// `CacheTtlInterceptor`); this only bounds how long a cold entry lingers in
/// the store before being dropped.
const Duration _kCacheEvictionBound = Duration(hours: 12);

/// [RequestOptions.extra] key carrying the TTL resolved for a request.
///
/// An explicit `null` means "do not cache". An absent key means "no endpoint
/// opinion", which falls back to [kDefaultCacheTtl].
const String kCacheTtlExtraKey = '@endpoint_cache_ttl@';

/// Response header used to pin the client-side freshness window.
const String kCacheControlHeader = 'cache-control';

/// The single in-memory store shared by every [CacheOptions] below.
///
/// [MemCacheStore] is an LRU capped at 7 MB, so it cannot grow unbounded, and
/// it is dropped on app restart. Every set of options must share this one
/// instance, otherwise reads and writes land in different stores.
final CacheStore apiCacheStore = MemCacheStore();

/// Builds the key a response is indexed under.
///
/// The package default keys on the URL alone. That is not enough here:
/// `APIInterceptor` sends `Accept-Language` per request, so a URL-only key
/// serves an Arabic body to an English session and vice versa after a language
/// switch.
///
/// Auth identity is deliberately *not* part of the key — the whole store is
/// dropped on sign-in/sign-out through [ApiCache.clear] instead, so no token
/// material ends up inside a cache key.
String apiCacheKeyBuilder({
  required Uri url,
  Map<String, String>? headers,
  Object? body,
}) {
  final language = headers?['Accept-Language'] ?? '';
  return '${CacheOptions.defaultCacheKeyBuilder(url: url)}|$language';
}

/// Global cache options used by the [DioCacheInterceptor].
///
/// - In-memory only, via the shared [apiCacheStore].
/// - GET only: [CacheOptions.allowPostMethod] stays `false`, so POST, PUT,
///   PATCH and DELETE are never read from or written to the cache.
/// - [CachePolicy.request] serves a cached body only while it is still fresh
///   and revalidates once it is not. Freshness is read from the
///   `Cache-Control: max-age` header that `CacheTtlInterceptor` stamps on each
///   response from the endpoint's TTL tier, which makes the TTL a fixed
///   lifetime measured from the moment the response was received.
final CacheOptions defaultCacheOptions = CacheOptions(
  store: apiCacheStore,
  policy: CachePolicy.request,
  maxStale: _kCacheEvictionBound,
  hitCacheOnErrorCodes: const [],
  hitCacheOnNetworkFailure: false,
  allowPostMethod: false,
  keyBuilder: apiCacheKeyBuilder,
);

/// Per-request options for endpoints that must always reach the server
/// (payments, one-shot tokens, anything personalised and volatile).
///
/// Bypasses the cache for both read and store, and deletes any entry that a
/// previous policy may have left behind for the same key.
final CacheOptions noCacheOptions = defaultCacheOptions.copyWith(
  policy: CachePolicy.noCache,
);

/// Per-request options that ignore the cached body but refresh the entry.
///
/// Use for explicit, user-triggered refreshes — pull-to-refresh, a retry
/// button — where the user expects a round trip regardless of the TTL:
///
/// ```dart
/// dio.get(path, options: forceRefreshCacheOptions.toOptions());
/// ```
final CacheOptions forceRefreshCacheOptions = defaultCacheOptions.copyWith(
  policy: CachePolicy.refreshForceCache,
);

/// Invalidation entry point for the API response cache.
abstract final class ApiCache {
  /// Drops every cached response.
  ///
  /// Call on sign-in, sign-out and account deletion. Cache keys are not scoped
  /// to a user, so entries fetched by the previous session must not survive an
  /// identity change.
  static Future<void> clear() => apiCacheStore.clean();

  /// Drops cached responses whose URL matches [pathPattern].
  ///
  /// Use after a mutation that invalidates a cached list, e.g.
  /// `ApiCache.invalidate(RegExp(r'/api/v1/places'))`.
  static Future<void> invalidate(RegExp pathPattern) =>
      apiCacheStore.deleteFromPath(pathPattern);
}
