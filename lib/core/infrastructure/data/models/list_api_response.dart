import 'api_response.dart';
import 'typed_api_response.dart';

/// A strongly typed API response whose payload is a list of objects.
///
/// This class extends [TypedAPIResponse] by converting the `data` field
/// of an API response into a `List<T>`. It also preserves the common
/// response metadata such as the status code, message, errors, and
/// pagination information.
///
/// Example:
/// ```dart
/// final response = ListAPIResponse<User>.fromJson(
///   statusCode: statusCode,
///   message: message,
///   json: json,
///   itemFromJson: User.fromJson,
/// );
///
/// final users = response.data;
/// ```
class ListAPIResponse<T> extends TypedAPIResponse<List<T>> {
  /// Creates a typed list API response.
  const ListAPIResponse({
    required super.data,
    required super.statusCode,
    super.message,
    super.errors,
    super.pagination,
  });

  /// Creates a [ListAPIResponse] from an existing [APIResponse].
  ///
  /// This constructor reuses the metadata from the base response while
  /// replacing the generic payload with a strongly typed list.
  ListAPIResponse.fromBase({required super.base, required super.data})
    : super.fromBase();

  /// Creates a [ListAPIResponse] from a JSON response.
  ///
  /// The `data` field is expected to contain a JSON array. Each item is
  /// converted into an instance of `T` using the provided [itemFromJson]
  /// mapper.
  ///
  /// If the `data` field is missing or is not a JSON array, an empty list
  /// is returned.
  factory ListAPIResponse.fromJson({
    required int? statusCode,
    required String? message,
    required Map<String, dynamic> json,
    required T Function(Map<String, dynamic>) itemFromJson,
  }) {
    final rawData = json['data'];

    final items = rawData is List
        ? rawData
              .whereType<Map<String, dynamic>>()
              .map(itemFromJson)
              .toList(growable: false)
        : <T>[];

    return ListAPIResponse.fromBase(
      data: items,
      base: APIResponse.fromJson(statusCode, message, json),
    );
  }
}
