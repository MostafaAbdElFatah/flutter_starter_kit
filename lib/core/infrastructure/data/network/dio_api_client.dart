import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:injectable/injectable.dart';

import '../../../assets/localization_keys.dart';
import '../../../utils/log.dart';
import 'api_client.dart';
import 'api_endpoint.dart';
import '../errors/failure.dart';
import 'api_cache_config.dart';
import 'api_response_parser.dart';

/// A concrete implementation of [ApiService] using the [Dio] package.
@LazySingleton(as: APIClient)
class DioAPIClient implements APIClient {
  final Dio _dio;
  final APIResponseParser _parser;

  /// Creates an instance of [DioApiService].
  ///
  /// - Parameter dio: A [Dio] instance for making HTTP requests.
  /// - Parameter connectivity: A [NetworkConnectivity] instance for  network connectivity.
  DioAPIClient(Dio dio, APIResponseParser parser)
    : _dio = dio,
      _parser = parser;

  /// Sends an HTTP GET request to the given [path].
  ///
  /// [data] can be used to send a request body (if needed, although uncommon for GET).
  /// [headers] contains optional HTTP headers.
  /// [queryParameters] contains optional query parameters appended to the URL.
  /// Returns a [Response] from the server.
  @override
  Future<Model> get<Model>(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    required APICallback mapper,
  }) => request(
    RequestOptions(
      path: path,
      data: data,
      headers: headers,
      method: HttpMethod.get.rawValue,
      queryParameters: queryParameters,
    ),
    mapper: mapper,
  );

  /// Sends an HTTP POST request to the given [path].
  ///
  /// [data] contains the request body.
  /// [headers] contains optional HTTP headers.
  /// [queryParameters] contains optional query parameters.
  /// Returns a [Response] from the server.
  @override
  Future<Model> post<Model>(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    required APICallback mapper,
  }) => request(
    RequestOptions(
      path: path,
      data: data,
      headers: headers,
      method: HttpMethod.post.rawValue,
      queryParameters: queryParameters,
    ),
    mapper: mapper,
  );

  /// Sends an HTTP PUT request to the given [path].
  ///
  /// [data] contains the request body.
  /// [headers] contains optional HTTP headers.
  /// [queryParameters] contains optional query parameters.
  /// Returns a [Response] from the server.
  @override
  Future<Model> put<Model>(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    required APICallback mapper,
  }) => request(
    RequestOptions(
      path: path,
      data: data,
      headers: headers,
      method: HttpMethod.put.rawValue,
      queryParameters: queryParameters,
    ),
    mapper: mapper,
  );

  /// Sends an HTTP DELETE request to the given [path].
  ///
  /// [data] contains the request body (if supported by the server).
  /// [headers] contains optional HTTP headers.
  /// [queryParameters] contains optional query parameters.
  /// Returns a [Response] from the server.
  @override
  Future<Model> delete<Model>(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    required APICallback mapper,
  }) => request(
    RequestOptions(
      path: path,
      data: data,
      headers: headers,
      method: HttpMethod.delete.rawValue,
      queryParameters: queryParameters,
    ),
    mapper: mapper,
  );

  /// Sends an HTTP PATCH request to the given [path].
  ///
  /// [data] contains the request body.
  /// [headers] contains optional HTTP headers.
  /// [queryParameters] contains optional query parameters.
  /// Returns a [Response] from the server.
  @override
  Future<Model> patch<Model>(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    required APICallback mapper,
  }) => request(
    RequestOptions(
      path: path,
      data: data,
      headers: headers,
      method: HttpMethod.patch.rawValue,
      queryParameters: queryParameters,
    ),
    mapper: mapper,
  );

  /// Fetches data from a specific [APIEndpoint] and decodes it into [Model].
  ///
  /// [target] specifies the API endpoint.
  /// [parser] is a callback function used to decode the JSON response.
  /// [isFormData] indicates if the request body should be sent as `multipart/form-data`.
  /// Returns an instance of [Model].
  /// Throws [NetworkFailure] or decoding error on failure.
  @override
  Future<Model> fetch<Model>({
    bool isFormData = false,
    required APIEndpoint target,
    required APICallback mapper,
  }) {
    final body = target.body;
    final queryParameters = target.queryParameters;
    final headers = target.headers ?? {};
    final diaHeaders = Map<String, String>.from(_dio.options.headers);
    headers.addAll(diaHeaders);

    // Remove null values from body and query parameters to prevent sending them in the request.
    body?.removeWhere((k, v) => v == null);
    queryParameters?.removeWhere((k, v) => v == null);
    final data = isFormData ? FormData.fromMap(body ?? {}) : body;

    // Resolve the cache policy for this endpoint. noCache endpoints (e.g.
    // payments) always reach the server; every other tier carries its TTL so
    // CacheTtlInterceptor can stamp it on the response. Mutations are filtered
    // out by the cache interceptor itself, so the tier only ever applies to GET.
    final cacheOptions = target.cache.options;

    return request(
      RequestOptions(
        data: data,
        headers: headers,
        path: target.path,
        method: target.method.rawValue,
        queryParameters: queryParameters,
        extra: {
          "endpoint": target,
          kCacheTtlExtraKey: target.cache.ttl,
          ...cacheOptions.toExtra(),
        },
      ),
      mapper: mapper,
    );
  }

  /// Sends a custom [RequestOptions] request and parses the response.
  ///
  /// [mapper] is a callback function that converts a JSON map to the desired [Model].
  /// Returns an instance of [Model] decoded from the response.
  /// Throws a [NetworkFailure] or decoding error if the request fails or parsing fails.
  @override
  Future<Model> request<Model>(
    RequestOptions options, {
    required APICallback mapper,
  }) async {
    try {
      // Make the HTTP request using Dio.
      final response = await _dio.fetch(options);

      // Parse the response data.
      //if (response.data is Map<String, dynamic>) {
      if (response.data is Map) {
        final data = Map<String, dynamic>.from(response.data as Map);
        //final data = response.data as Map<String, dynamic>;
        final statusCode = response.statusCode;
        final message = response.statusMessage;

        // Use the provided parser function to create the model instance.
        return await _parser.parse<Model>(
          statusCode: statusCode,
          message: message,
          data: data,
          parser: mapper,
        );
      } else {
        throw FailureType.invalidData;
      }
    } on DioException catch (error, stackTrace) {
      Log.error('[DIO API Exception]', error: error, stackTrace: stackTrace);
      // Handle specific Dio errors.
      if (error.type == DioExceptionType.badResponse &&
          error.response?.data != null &&
          error.response?.data is Map<String, dynamic>) {
        final errorData = error.response!.data as Map<String, dynamic>;
        final statusCode = error.response!.statusCode;
        final message =
            error.response!.statusMessage ?? LocalizationKeys.unknownError;
        // Attempt to create a model from the error response.
        return _parser.parse<Model>(
          statusCode: statusCode,
          message: message,
          data: errorData,
          parser: mapper,
        );
      }

      // For other types of Dio errors, throw a generic NetworkFailure.
      throw Failure.handle(error);
    } catch (error, stackTrace) {
      Log.error('[API Exception]', error: error, stackTrace: stackTrace);
      throw Failure.handle(error);
    }
  }
}
