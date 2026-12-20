import '../../../utils/responsive/responsive_layout.dart';

/// Parameters used for paginated API requests.
///
/// This class encapsulates the pagination information sent to the server,
/// including the current page number and the number of items requested
/// per page.
///
/// Example:
/// ```dart
/// final params = PaginationParams(
///   page: 2,
///   limit: 20,
/// );
///
/// api.get(
///   '/users',
///   queryParameters: params.toQueryParams(),
/// );
/// ```
class PaginationParams {
  /// The page number to retrieve.
  ///
  /// Defaults to `1`.
  final int page;

  /// The maximum number of items to return per page.
  ///
  /// Defaults to `15`.
  final int limit;

  /// Creates pagination parameters for an API request.
  const PaginationParams({this.page = 1, this.limit = 15});

  /// Converts this object into query parameters expected by the API.
  ///
  /// Returns a map containing:
  /// - `page`: The current page number.
  /// - `per_page`: The number of items per page after applying
  ///   the application's page limit validation (`pageLimit`).
  Map<String, dynamic> toQueryParams() => {
    'page': page,
    'per_page': limit.pageLimit,
  };
}
