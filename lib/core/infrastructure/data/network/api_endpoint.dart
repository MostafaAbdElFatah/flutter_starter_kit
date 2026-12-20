import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

import 'api_cache_config.dart';

/// Enum representing HTTP methods.
enum HttpMethod { get, post, put, delete, patch, head, options }

/// How long an endpoint's response stays fresh in the client-side cache.
///
/// Only affects GET requests — POST, PUT, PATCH and DELETE are never cached.
/// Pick the tier from how fast the data actually changes, not from how often
/// the screen asks for it: a shorter TTL costs a round trip, a longer one shows
/// the user data that has already moved on.
enum EndpointCache {
  /// 15s — live status: availability, "open now", counters, queue length.
  live(Duration(seconds: 15)),

  /// 30s — fast-moving data that still tolerates a short delay.
  volatile(Duration(seconds: 30)),

  /// 1min — the global default: standard lists and feeds.
  defaultTtl(kDefaultCacheTtl),

  /// 5min — slow-moving lists: ads, banners, curated feeds.
  feed(Duration(minutes: 5)),

  /// 15min — catalog data: places, products, detail pages.
  catalog(Duration(minutes: 15)),

  /// 30min — per-user data that rarely changes mid-session: profile, settings.
  profile(Duration(minutes: 30)),

  /// 6h — static configuration: enums, categories, cities, countries.
  staticData(Duration(hours: 6)),

  /// Never cached. Always reaches the server (payments, personalised lists).
  noCache(null);

  const EndpointCache(this.ttl);

  /// How long a response for this tier stays fresh, or `null` to skip caching.
  final Duration? ttl;

  /// The cache options to attach to a request using this tier.
  CacheOptions get options =>
      this == EndpointCache.noCache ? noCacheOptions : defaultCacheOptions;
}

/// Extension to get the raw string value for an [HttpMethod].
extension HttpMethodExtension on HttpMethod {
  /// The uppercase string representation of the HTTP method (e.g., 'GET').
  String get rawValue {
    switch (this) {
      case HttpMethod.get:
        return 'GET';
      case HttpMethod.post:
        return 'POST';
      case HttpMethod.put:
        return 'PUT';
      case HttpMethod.delete:
        return 'DELETE';
      case HttpMethod.patch:
        return 'PATCH';
      case HttpMethod.head:
        return 'HEAD';
      case HttpMethod.options:
        return 'OPTIONS';
    }
  }
}

/// Represents an API endpoint with all necessary details for an HTTP requests.
///
/// This class is immutable and provides a structured way to define API endpoints.
/// It supports two types of endpoints:
/// 1.  **Composite**: A relative path that is combined with a scaffold URL.
/// 2.  **Full URL**: A complete, absolute URL that is used as-is.
class APIEndpoint {
  /// The full, absolute URL for the requests. Is `null` for composite endpoints.
  final String? fullUrl;

  /// The relative endpoint path. Is `null` for full URL endpoints.
  final String? _endpoint;

  /// The HTTP method for the requests (e.g., GET, POST).
  final HttpMethod method;

  /// The body of the requests, used for POST, PUT, and PATCH requests.
  final Map<String, dynamic>? body;

  /// The headers to be included in the requests.
  final Map<String, dynamic>? headers;

  /// The query parameters to be appended to the URL.
  final Map<String, dynamic>? queryParameters;

  /// Client-side cache behaviour for this endpoint. Defaults to the short TTL.
  final EndpointCache cache;

  /// Creates a composite endpoint with a relative [endpoint] path.
  ///
  /// The [endpoint] will be combined with a scaffold URL by the HTTP client.
  /// Creates a standard API endpoint with automatic versioning
  const APIEndpoint({
    required String endpoint,
    required this.method,
    String apiVersion = 'v1',
    this.queryParameters,
    this.headers,
    this.body,
    this.cache = EndpointCache.defaultTtl,
  }) : fullUrl = null,
       _endpoint = '/api/$apiVersion$endpoint';

  /// Creates a custom API endpoint without automatic versioning
  const APIEndpoint.custom({
    required String this._endpoint,
    required this.method,
    this.queryParameters,
    this.headers,
    this.body,
    this.cache = EndpointCache.defaultTtl,
  }) : fullUrl = null;

  /// Creates an endpoint with a full, absolute URL.
  ///
  /// The [fullUrl] will be used directly by the HTTP client, ignoring any scaffold URL.
  const APIEndpoint.fullUrl({
    required this.fullUrl,
    required this.method,
    this.queryParameters,
    this.headers,
    this.body,
    this.cache = EndpointCache.defaultTtl,
  }) : _endpoint = null;

  /// Returns `true` if this endpoint uses a full, absolute URL.
  bool get isFullUrl => fullUrl != null;

  /// Returns `true` if this endpoint uses a relative path to be combined with a scaffold URL.
  bool get isCompositeUrl => _endpoint != null;

  /// Returns the configured URL part, either the full URL or the relative endpoint path.
  ///
  /// The constructors guarantee that this will not throw an error, as either
  /// [fullUrl] or [endpoint] will be non-null.
  String get path => isFullUrl ? fullUrl! : _endpoint!;
}
