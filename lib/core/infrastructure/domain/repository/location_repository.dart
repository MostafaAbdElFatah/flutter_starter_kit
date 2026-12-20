import '../../domain/entities/location.dart';

/// Contract for retrieving the device location.
abstract class LocationRepository {
  /// Returns the current device [Location], or `null` if it can't be resolved
  /// (permission denied, services off, or lookup failure).
  Future<Location?> getCurrentLocation();
}
