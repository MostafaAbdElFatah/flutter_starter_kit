import 'package:injectable/injectable.dart';

import '../../domain/entities/location.dart';
import '../../../services/location_services.dart';
import '../../domain/repository/location_repository.dart';

/// Default implementation of [LocationRepository].
///
/// This repository retrieves the device's current location using
/// [LocationService].
///
/// To avoid issuing multiple location requests simultaneously,
/// concurrent callers share the same in-flight request until it
/// completes.
///
/// If acquiring the current location times out or fails, the repository
/// falls back to the device's last known location.
@LazySingleton(as: LocationRepository)
class LocationRepositoryImpl implements LocationRepository {
  /// Maximum time to wait for the current location before falling back
  /// to the last known location.
  static const Duration _locationTimeout = Duration(seconds: 1);

  /// The currently executing location request, if any.
  ///
  /// This prevents multiple concurrent requests from querying the
  /// location service simultaneously.
  Future<Location?>? _inFlightLocationRequest;

  /// Returns the device's current location.
  ///
  /// If another location request is already in progress, the existing
  /// request is returned instead of starting a new one.
  ///
  /// Returns `null` if no location can be obtained.
  @override
  Future<Location?> getCurrentLocation() {
    final inFlight = _inFlightLocationRequest;
    if (inFlight != null) return inFlight;

    final request = _resolveCurrentLocation();
    _inFlightLocationRequest = request;

    return request.whenComplete(() {
      if (identical(_inFlightLocationRequest, request)) {
        _inFlightLocationRequest = null;
      }
    });
  }

  /// Attempts to resolve the device's current location.
  ///
  /// The lookup strategy is:
  /// 1. Request the current location.
  /// 2. If the request exceeds [_locationTimeout], use the last known
  ///    location.
  /// 3. If an error occurs, attempt to retrieve the last known location.
  /// 4. Return `null` if no location is available.
  Future<Location?> _resolveCurrentLocation() async {
    try {
      final position = await LocationService.getCurrentLocation().timeout(
        _locationTimeout,
        onTimeout: LocationService.getLastKnownPosition,
      );

      if (position == null) return null;

      return Location(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      try {
        final position = await LocationService.getLastKnownPosition();

        if (position == null) return null;

        return Location(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } catch (_) {
        return null;
      }
    }
  }
}
