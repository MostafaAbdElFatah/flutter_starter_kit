import 'package:equatable/equatable.dart';

import '../../domain/entities/pagination_result.dart';

/// Base state for paginated list features.
///
/// This abstract class contains the common pagination state shared across
/// different list-based screens, including:
/// - Loaded items.
/// - Current page.
/// - Whether additional pages are available.
/// - Loading status.
///
/// Extend this class to create feature-specific states.
///
/// Example:
/// ```dart
/// class ProductsState extends ListPaginatedState<Product> {
///   const ProductsState({
///     required super.items,
///     required super.currentPage,
///     required super.hasMore,
///     super.isLoading,
///   });
/// }
/// ```
abstract class ListPaginatedState<T> extends Equatable {
  /// The items currently loaded.
  final List<T> items;

  /// The current page returned by the API.
  final int currentPage;

  /// Indicates whether more pages can be loaded.
  final bool hasMore;

  /// Indicates whether a pagination request is currently in progress.
  final bool isLoading;

  /// Creates a paginated state from explicit values.
  const ListPaginatedState({
    required this.items,
    required this.currentPage,
    required this.hasMore,
    this.isLoading = false,
  });

  /// Creates a paginated state from a [PaginatedResult].
  ///
  /// The [hasMore] value is automatically calculated by comparing the
  /// current page with the last available page.
  ListPaginatedState.paginated(
    PaginatedResult<T> result, {
    this.isLoading = false,
  }) : items = result.items,
       currentPage = result.currentPage,
       hasMore = result.currentPage != result.lastPage;

  /// The next page that should be requested.
  ///
  /// Typically used when loading additional data.
  int get nextPage => currentPage + 1;

  @override
  List<Object?> get props => [items, currentPage, hasMore, isLoading];
}
