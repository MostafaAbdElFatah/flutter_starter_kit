import '../datetime/datetime_extension.dart';

/// Helpers that treat an [int] as a duration in seconds.
extension IntToString on int {
  /// Interprets this int as seconds and formats it (e.g. countdown `mm:ss`).
  String get formattedString => Duration(seconds: this).secondFormattedString;
}
