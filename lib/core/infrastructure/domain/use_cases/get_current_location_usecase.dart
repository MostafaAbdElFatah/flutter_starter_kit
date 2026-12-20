import 'package:injectable/injectable.dart';

import '../entities/location.dart';
import '../repository/location_repository.dart';
import 'usecase.dart';

/// Retrieves the user's current location from the location repository.
///
/// This use case is the domain-layer entry point for obtaining the latest
/// available device coordinates. It keeps location retrieval outside the
/// presentation layer and allows widgets/Cubits to remain repository-agnostic.
///
/// Constructor parameters:
/// - `repository`: Required [LocationRepository] implementation used to resolve
///   the current [Location]. It may return `null` when location is unavailable.
///
/// Example usage:
/// ```dart
/// final location = await getCurrentLocationUseCase(const NoParams());
/// if (location != null) {
///   // Use selected location.
/// }
/// ```
@lazySingleton
class GetCurrentLocationUseCase
    extends AsyncUseCase<LocationRepository, Location?, NoParams> {
  // ================================
  //          Constructor
  // ================================

  /// Creates a [GetCurrentLocationUseCase].
  ///
  /// - `repository`: Required location repository used to fetch coordinates.
  GetCurrentLocationUseCase(super.repository);

  // ================================
  //          UseCase Call
  // ================================

  @override
  Future<Location?> call(NoParams params) => repository.getCurrentLocation();
}
