import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../extensions/iterable/json_parsing_extensions.dart';
import '../../domain/entities/location.dart';

/// Data model representing a geographic location.
///
/// This model extends the domain [Location] entity and provides
/// JSON serialization/deserialization as well as conversion utilities
/// for use with the Google Maps Flutter package.
class LocationModel extends Location {
  /// Creates a location model.
  const LocationModel({required super.latitude, required super.longitude});

  // ================================
  //            Factories
  // ================================

  /// Creates a [LocationModel] from a JSON object.
  ///
  /// Both latitude and longitude values may be either numeric or string
  /// representations of numbers.
  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
    latitude: json.getDouble('latitude'),
    longitude: json.getDouble('longitude'),
  );

  /// Creates a [LocationModel] from a domain [Location] entity.
  factory LocationModel.fromEntity(Location entity) =>
      LocationModel(latitude: entity.latitude, longitude: entity.longitude);

  // ================================
  //           Serialization
  // ================================

  /// Converts this model into a JSON object.
  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };

  /// Converts this model into its corresponding domain entity.
  Location toEntity() => Location(latitude: latitude, longitude: longitude);

  // ================================
  //            Getters
  // ================================

  /// Returns this location as a Google Maps [LatLng] instance.
  ///
  /// Useful when working with markers, polylines, and camera positions.
  LatLng get latLng => LatLng(latitude, longitude);

  // ================================
  //          Helper Methods
  // ================================
}
