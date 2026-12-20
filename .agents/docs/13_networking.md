# 13 — Networking

> The HTTP stack: `APIClient`/`DioAPIClient`, `APIEndpoint`, `APIInterceptor`,
> `APIResponseParser`, response envelopes, connectivity, and isolate parsing.

---

## Introduction

Networking is fully abstracted behind `core/infrastructure/data/network`. Features
never touch Dio directly; they declare endpoints and call the base
`RemoteDataSource` helpers (`fetch`/`getSingle`/`getList`), which route through the
injected `APIClient` (implemented by `DioAPIClient`). Cross-cutting concerns — auth
headers, API key, language, base URL, logging, connectivity, isolate parsing — are
handled centrally.

---

## Theory

A network layer should present a small, typed surface (`getSingle<T>`,
`getList<T>`) and hide transport details. Requests are described declaratively as
`APIEndpoint` values; an interceptor injects headers and base URL; responses are
parsed off the main isolate into typed envelopes; errors are normalized to
`Failure`. This isolates the app from Dio specifics and backend churn.

---

## Architecture

```
core/infrastructure/data/network/
├── api_client.dart           # abstract APIClient (get/post/put/delete/patch/request/fetch)
├── dio_api_client.dart       # DioAPIClient (@LazySingleton as APIClient)
├── api_endpoint.dart         # APIEndpoint + HttpMethod (+ /api/v1 versioning)
├── api_interceptor.dart      # APIInterceptor (X-Api-Key, Accept-Language, Bearer, baseUrl)
├── api_response_parser.dart  # APIResponseParser + IsolateAPIResponseParser
├── dio_module.dart           # NetworkModule provides configured Dio
└── network_connectivity.dart # NetworkConnectivity (+ Impl over connectivity_plus)

core/infrastructure/data/models/
├── api_response.dart         # APIResponse + Pagination
├── typed_api_response.dart   # TypedAPIResponse<T> (single item)
└── list_api_response.dart    # ListAPIResponse<T> (list of items)

core/infrastructure/data/data_sources/remote_datasource.dart  # base with fetch/getSingle/getList
```

---

## Request lifecycle

```
RemoteDataSource.getSingle<T>(target, mapper)
  → _ensureConnectivity()  (throws FailureType.noInternetConnection if offline)
  → apiClient.fetch<TypedAPIResponse<T>>(target, mapper)
     → build RequestOptions from APIEndpoint (path, method, body, headers, extra{endpoint})
     → Dio.fetch(options)
        → APIInterceptor.onRequest: add X-Api-Key, Accept-Language, Bearer; set baseUrl; strip endpoint
     → response.data (Map) → APIResponseParser.parse (isolate) → mapper → TypedAPIResponse<T>
  ← TypedAPIResponse<T>   (isSuccess / requireData / errorMessage)
```

---

## Endpoints

`APIEndpoint` is an immutable request descriptor. Three constructors:

- `APIEndpoint(endpoint: '/login', method: ...)` → auto-prefixes `/api/v1`.
- `APIEndpoint.custom(endpoint: '/x', method: ...)` → no version prefix.
- `APIEndpoint.fullUrl(fullUrl: 'https://...', method: ...)` → absolute URL.

```dart
@lazySingleton
class AuthEndpoints {
  APIEndpoint login(LoginCredentials c) => APIEndpoint(endpoint: '/login', method: HttpMethod.post, body: c.toQueryParams());
  APIEndpoint logout() => APIEndpoint(endpoint: '/logout', method: HttpMethod.post);
}
```

Endpoints carry `body`, `headers`, and `queryParameters`; null values are stripped
by the client before sending.

---

## The APIClient contract

```dart
abstract class APIClient {
  Future<Model> get<Model>(String path, {dynamic data, Map<String,dynamic>? headers, Map<String,dynamic>? queryParameters, required APICallback mapper});
  // post/put/delete/patch analogous
  Future<Model> request<Model>(RequestOptions options, {required APICallback mapper});
  Future<Model> fetch<Model>({bool isFormData = false, required APIEndpoint target, required APICallback mapper});
}

typedef APICallback<T> = T Function(int? statusCode, String? message, Map<String, dynamic> json);
```

`DioAPIClient` implements it, funneling all verbs through `request` and delegating
parsing to `APIResponseParser`. On `DioException.badResponse` it still parses the
error body (so `errorMessage` is available); otherwise it throws `Failure.handle(error)`.

---

## Interceptor (real)

```dart
@lazySingleton
class APIInterceptor extends Interceptor {
  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.headers['X-Api-Key'] = _appConfig.apiKey;
    options.headers['Accept-Language'] = _appLocaleState.current.languageCode;
    final token = await _secureStorage.getToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    final endpoint = options.extra['endpoint'] as APIEndpoint?;
    if (endpoint != null && endpoint.isCompositeUrl) options.baseUrl = _appConfig.baseUrl;
    options.extra.remove('endpoint');
    super.onRequest(options, handler);
  }
}
```

The base URL comes from `AppConfig` (flavor-specific), so networking is
flavor-aware without any caller changes.

---

## Response envelopes

```dart
class APIResponse extends Equatable {
  final int statusCode; final String? message; final Pagination? pagination; final Map<String,dynamic>? errors;
  bool get isSuccess => statusCode >= 200 && statusCode < 300;
  String get errorMessage; // consolidates message + errors map
}
class TypedAPIResponse<T> extends APIResponse { final T? data; T get requireData; }
class ListAPIResponse<T> extends TypedAPIResponse<List<T>> { ... }
```

Data sources check `isSuccess`, then read `requireData`, else throw
`ServerException(response.errorMessage)`.

---

## Isolate parsing

`IsolateAPIResponseParser` parses JSON in an isolate via `PayloadParser`, falling
back to the main isolate on failure (logged). This keeps large payload
deserialization off the UI thread.

```dart
@LazySingleton(as: APIResponseParser)
class IsolateAPIResponseParser implements APIResponseParser {
  Future<T> parse<T>({required int? statusCode, required String? message, required Map<String,dynamic> data, required APICallback parser}) async {
    try { return _payloadParser.parse<T>(...); }
    catch (e, s) { Log.warning('Isolate parsing failed, fallback to main isolate.'); return parser(statusCode, message, data) as T; }
  }
}
```

---

## Connectivity

`RemoteDataSource` calls `_ensureConnectivity()` before every request; offline
throws `FailureType.noInternetConnection` before any socket is opened.

```dart
@LazySingleton(as: NetworkConnectivity)
class NetworkConnectivityImpl implements NetworkConnectivity {
  Future<bool> get isConnected async {
    final r = await _connectivity.checkConnectivity();
    return r.contains(ConnectivityResult.mobile) || r.contains(ConnectivityResult.wifi);
  }
}
```

---

## Dependency Graph

```
RemoteDataSource(base) ─► APIClient (DioAPIClient) ─► Dio(interceptor) ─► API
        │                       └► APIResponseParser (isolate)
        └► NetworkConnectivity
APIInterceptor ─► AppConfig (apiKey, baseUrl), AppLocaleState (language), SecureStorage (token)
```

## ASCII Diagram — headers injection

```
fetch(endpoint)
  → RequestOptions(extra: {endpoint})
  → Dio.fetch → APIInterceptor.onRequest
       + X-Api-Key: <appConfig.apiKey>
       + Accept-Language: <current locale>
       + Authorization: Bearer <secure token?>
       + baseUrl = appConfig.baseUrl (composite endpoints)
  → API
```

## Real-world Example

`AuthRemoteDataSourceImpl.login` calls `getSingle<LoginUserModel>` with
`_endpoints.login(credentials)` and `LoginUserModel.fromJson`. Connectivity, auth
headers, base URL, isolate parsing, and error normalization all happen without a
single line of Dio in the feature.

## Best Practices

- Describe requests as `APIEndpoint`s in a feature endpoint provider.
- Use `getSingle`/`getList` for enveloped responses; `fetch<APIResponse>` for
  action endpoints (logout, delete).
- Let the interceptor own headers/base URL — never set them per call.
- Keep timeouts and logger config in `NetworkModule`.

## Anti-patterns

- `Dio()` inside a feature.
- Setting `Authorization`/`X-Api-Key` manually in a data source.
- Parsing large lists synchronously on the UI isolate.
- Hardcoding base URLs (they come from `AppConfig`).

## Do / Don't

| Do | Don't |
|----|-------|
| `getSingle<T>(endpoint, T.fromJson)` | `Dio().get(url)` in a feature |
| Interceptor injects token | Manual `Authorization` header |
| `APIEndpoint(endpoint: '/x')` (versioned) | Inline full URLs |
| Check `isSuccess` then `requireData` | Read `data` blindly |

## Bad Example

```dart
// ❌ raw Dio, manual headers, no connectivity, no parsing isolate
final res = await Dio().get('https://api/v1/login', options: Options(headers: {'Authorization': 'Bearer $t'}));
return LoginUserModel.fromJson(res.data['data']);
```

## Refactoring Example

Replace the above with an `AuthEndpoints.login(...)` + `getSingle<LoginUserModel>`
call. Remove header handling (interceptor does it) and base URL (AppConfig does it).

## Interview Notes

- The client is contract-first (`APIClient`), Dio-backed, isolate-parsed.
- `APIEndpoint` encodes versioning and URL mode; the interceptor centralizes
  cross-cutting request mutation.

## Performance Notes

- Isolate parsing avoids jank on large payloads.
- 30s connect/receive timeouts; connectivity short-circuits offline calls.
- Null-stripping trims payload size.

## Security Notes

- API key and bearer token injected centrally; never logged in release
  (`PrettyDioLogger` is debug-only).
- Base URL and API key are flavor/env-scoped via `AppConfig`.
- See [22_security.md](22_security.md) for TLS/pinning guidance.

## Testing Notes

- Mock `APIClient` to unit-test data sources.
- Mock `NetworkConnectivity` to test offline paths.
- Assert `ServerException` is thrown on non-success envelopes.

## PR Checklist

- [ ] No Dio in features.
- [ ] Endpoints defined in the feature's endpoint provider.
- [ ] Uses `fetch`/`getSingle`/`getList`.
- [ ] Success checked before `requireData`.

## Architecture Checklist

- [ ] Headers/base URL via interceptor + `AppConfig`.
- [ ] Parsing via `APIResponseParser`.
- [ ] Errors normalized to `Failure`.

## References

- [07_data_layer.md](07_data_layer.md) · [14_error_handling.md](14_error_handling.md) · [12_dependency_injection.md](12_dependency_injection.md) · [22_security.md](22_security.md) · [24_flavors.md](24_flavors.md)

## Decision Notes

- **DN-13** Even on `badResponse`, the client parses the error body so
  `errorMessage` is meaningful; only non-response Dio errors become
  `Failure.handle(error)`.

## Summary

Networking is a contract-first, Dio-backed stack. Features declare `APIEndpoint`s
and call `fetch`/`getSingle`/`getList`; the interceptor injects API key, language,
bearer token, and base URL; responses are parsed off-isolate into typed envelopes;
connectivity is checked up front; and all errors normalize to `Failure`. No feature
ever imports Dio.
