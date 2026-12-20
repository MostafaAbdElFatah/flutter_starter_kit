import 'package:intl/intl.dart';

/// Numeric-formatting helpers for [double] values (money and grouped numbers).
extension DoubleFormatting on double {
  /// Formats with thousands separators and one decimal, e.g. `1,234.5`.
  String get formattedWithComma => NumberFormat('#,##0.0').format(this);

  /// Formats as a price: no decimals when whole, otherwise two decimals.
  String get formatPrice {
    if (this == roundToDouble()) {
      return toStringAsFixed(0);
    }
    return toStringAsFixed(2);
  }
}
