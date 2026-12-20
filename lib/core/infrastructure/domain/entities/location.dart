/// An immutable geographic coordinate (latitude/longitude) used across the
/// domain layer, independent of any maps SDK type.
class Location {
  const Location({required this.latitude, required this.longitude});

  // ================================
  //            Fields
  // ================================

  /// Degrees north/south.
  final double latitude;

  /// Degrees east/west.
  final double longitude;

  // ================================
  //          Zero Constant
  // ================================

  /// The null-island origin `(0, 0)`, used as a sentinel/default.
  static const Location zero = Location(latitude: 0.0, longitude: 0.0);

  // ================================
  //            CopyWith
  // ================================

  Location copyWith({double? latitude, double? longitude}) => Location(
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
  );

  // ================================
  //         Equality & Hash
  // ================================

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Location &&
          other.latitude == latitude &&
          other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  // ================================
  //           ToString
  // ================================

  @override
  String toString() => 'Location(latitude: $latitude, longitude: $longitude)';
}
