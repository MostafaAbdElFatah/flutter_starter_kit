import 'package:equatable/equatable.dart';

import '../../../assets/localization_keys.dart';

/// Represents a standard API response.
///
/// This class encapsulates the common metadata returned by API endpoints,
/// including the HTTP status code, response message, validation errors,
/// and pagination information.
///
/// Use [TypedAPIResponse] or [ListAPIResponse] when the response contains
/// strongly typed data.
class APIResponse extends Equatable {
  /// Creates an API response.
  const APIResponse({
    required this.statusCode,
    this.message,
    this.errors,
    this.pagination,
  });

  /// Creates an [APIResponse] by copying the metadata from another instance.
  ///
  /// This constructor is primarily intended for subclasses such as
  /// [TypedAPIResponse] and [ListAPIResponse].
  APIResponse.fromBase(APIResponse base)
    : statusCode = base.statusCode,
      message = base.message,
      errors = base.errors,
      pagination = base.pagination;

  /// The HTTP status code returned by the server.
  final int statusCode;

  /// A human-readable message returned by the server.
  ///
  /// This may represent either a success or an error message.
  final String? message;

  /// Pagination information, if the response is paginated.
  final Pagination? pagination;

  /// Validation or field-specific errors returned by the server.
  ///
  /// The exact structure depends on the backend implementation.
  final Map<String, dynamic>? errors;

  /// Whether the response represents a successful HTTP request.
  ///
  /// Returns `true` for status codes in the range `200..299`.
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// Returns a copy of this response with the provided values replaced.
  APIResponse copyWith({
    int? statusCode,
    String? message,
    Map<String, dynamic>? errors,
    Pagination? pagination,
  }) => APIResponse(
    statusCode: statusCode ?? this.statusCode,
    message: message ?? this.message,
    pagination: pagination ?? this.pagination,
    errors: errors ?? this.errors,
  );

  /// Creates an [APIResponse] from a JSON object.
  ///
  /// The HTTP status code and fallback message are typically supplied by
  /// the networking layer, while the remaining fields are parsed from
  /// the response body.
  factory APIResponse.fromJson(
    int? statusCode,
    String? message,
    Map<String, dynamic> json,
  ) => APIResponse(
    statusCode: statusCode ?? 0,
    message: json['message'] ?? message,
    errors: json['errors'],
    pagination: json['pagination'] == null
        ? null
        : Pagination.fromJson(json['pagination']),
  );

  /// Converts this response into a JSON map.
  Map<String, dynamic> toJson() => {
    'statusCode': statusCode,
    'message': message,
    'pagination': pagination?.toJson(),
    'errors': errors,
  };

  /// Returns a user-friendly error message.
  ///
  /// The returned string combines the primary [message] with any validation
  /// errors contained in [errors].
  ///
  /// If no message is available, a localized generic error message is used.
  String get errorMessage {
    final trimmedMessage =
        message?.trim() ?? LocalizationKeys.error.localized();

    final List<String> parts = [
      if (trimmedMessage.isNotEmpty) trimmedMessage,
      if (errors?.values != null && errors!.values.isNotEmpty)
        ...errors!.values.map((value) {
          if (value is List) {
            return value.join('\n');
          } else if (value is String) {
            return value;
          }
          return 'N/A';
        }),
    ];
    final Iterable<String> nonEmptyParts = parts.where(
      (part) => part.isNotEmpty,
    );
    final String combinedContent = nonEmptyParts.join('\n');
    return combinedContent;
  }

  @override
  List<Object?> get props => [statusCode, message, errors];
}

/// Pagination metadata returned by paginated API endpoints.
///
/// This class contains information about the current page, total number
/// of records, available pages, and navigation URLs.
class Pagination extends Equatable {
  /// Creates pagination metadata.
  const Pagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
    required this.path,
    required this.firstPageUrl,
    required this.lastPageUrl,
    required this.nextPageUrl,
    required this.prevPageUrl,
  });

  /// The current page number.
  final int currentPage;

  /// The last available page.
  final int lastPage;

  /// The number of items returned per page.
  final int perPage;

  /// The total number of available items.
  final int total;

  /// The index of the first item on the current page.
  final int from;

  /// The index of the last item on the current page.
  final int to;

  /// The base endpoint path.
  final String? path;

  /// URL of the first page.
  final String? firstPageUrl;

  /// URL of the last page.
  final String? lastPageUrl;

  /// URL of the next page, if available.
  final String? nextPageUrl;

  /// URL of the previous page, if available.
  final String? prevPageUrl;

  /// Returns a copy of this pagination object with updated values.
  Pagination copyWith({
    int? currentPage,
    int? lastPage,
    int? perPage,
    int? total,
    int? from,
    int? to,
    String? path,
    String? firstPageUrl,
    String? lastPageUrl,
    String? nextPageUrl,
    String? prevPageUrl,
  }) => Pagination(
    currentPage: currentPage ?? this.currentPage,
    lastPage: lastPage ?? this.lastPage,
    perPage: perPage ?? this.perPage,
    total: total ?? this.total,
    from: from ?? this.from,
    to: to ?? this.to,
    path: path ?? this.path,
    firstPageUrl: firstPageUrl ?? this.firstPageUrl,
    lastPageUrl: lastPageUrl ?? this.lastPageUrl,
    nextPageUrl: nextPageUrl ?? this.nextPageUrl,
    prevPageUrl: prevPageUrl ?? this.prevPageUrl,
  );

  /// Creates pagination metadata from a JSON object.
  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    currentPage: json["current_page"],
    lastPage: json["last_page"],
    perPage: json["per_page"],
    total: json["total"],
    from: json["from"],
    to: json["to"],
    path: json["path"],
    firstPageUrl: json["first_page_url"],
    lastPageUrl: json["last_page_url"],
    nextPageUrl: json["next_page_url"],
    prevPageUrl: json["prev_page_url"],
  );

  /// Converts this object into a JSON map.
  Map<String, dynamic> toJson() => {
    "current_page": currentPage,
    "last_page": lastPage,
    "per_page": perPage,
    "total": total,
    "from": from,
    "to": to,
    "path": path,
    "first_page_url": firstPageUrl,
    "last_page_url": lastPageUrl,
    "next_page_url": nextPageUrl,
    "prev_page_url": prevPageUrl,
  };

  @override
  String toString() =>
      "$currentPage, $lastPage, $perPage, $total, $from, $to, $path, $firstPageUrl, $lastPageUrl, $nextPageUrl, $prevPageUrl, ";

  @override
  List<Object?> get props => [
    currentPage,
    lastPage,
    perPage,
    total,
    from,
    to,
    path,
    firstPageUrl,
    lastPageUrl,
    nextPageUrl,
    prevPageUrl,
  ];
}
