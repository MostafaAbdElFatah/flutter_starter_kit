import '../errors/failure.dart';
import 'api_response.dart';

/// A strongly typed API response.
///
/// This class extends [APIResponse] by providing a typed `data` payload
/// while preserving the common response metadata such as status code,
/// message, validation errors, and pagination.
///
/// Example:
/// ```dart
/// final response = TypedAPIResponse<User>.fromJson(
///   statusCode: statusCode,
///   message: message,
///   json: json,
///   itemFromJson: User.fromJson,
/// );
///
/// final user = response.requireData;
/// ```
class TypedAPIResponse<T> extends APIResponse {
  /// Creates a typed API response.
  const TypedAPIResponse({
    this.data,
    required super.statusCode,
    super.message,
    super.errors,
    super.pagination,
  });

  /// Creates a typed response from an existing [APIResponse].
  ///
  /// This constructor copies all response metadata from the base response
  /// while replacing the payload with a strongly typed value.
  TypedAPIResponse.fromBase({required APIResponse base, this.data})
    : super.fromBase(base);

  /// The parsed response payload.
  ///
  /// This value is `null` when the API response does not contain a valid
  /// `data` object or when parsing fails.
  final T? data;

  /// Returns the response data.
  ///
  /// Throws [FailureType.invalidData] if [data] is `null`.
  T get requireData {
    if (data != null) return data as T;
    throw FailureType.invalidData;
  }

  /// Creates a [TypedAPIResponse] from a JSON response.
  ///
  /// The `data` field is expected to be a JSON object. If present,
  /// it is converted into an instance of `T` using [itemFromJson].
  ///
  /// If the `data` field is missing or is not a JSON object,
  /// the resulting [data] will be `null`.
  factory TypedAPIResponse.fromJson({
    required int? statusCode,
    required String? message,
    required Map<String, dynamic> json,
    required T Function(Map<String, dynamic>) itemFromJson,
  }) {
    final rawData = json['data'];

    return TypedAPIResponse.fromBase(
      data: rawData is Map<String, dynamic> ? itemFromJson(rawData) : null,
      base: APIResponse.fromJson(statusCode, message, json),
    );
  }
}
