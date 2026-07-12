import 'package:flutter/material.dart';

import '../palette/brand_colors.dart';

/// Selectable accent colors for runtime theme customization.
enum AppAccent {
  brown(color: BrandColors.accentBrown, id: 'brown', displayName: 'Brown'),
  green(color: BrandColors.accentGreen, id: 'green', displayName: 'Green'),
  terracotta(
    color: BrandColors.accentTerracotta,
    id: 'terracotta',
    displayName: 'Terracotta',
  ),
  blue(color: BrandColors.accentBlue, id: 'blue', displayName: 'Blue');

  const AppAccent({
    required this.color,
    required this.id,
    required this.displayName,
  });

  /// The accent [Color] applied to [ColorScheme.primary].
  final Color color;

  /// Stable identifier for persistence (e.g. SharedPreferences, Hive).
  final String id;

  /// Human-readable label for settings UI.
  final String displayName;

  /// Resolves an accent from a persisted [id].
  ///
  /// Falls back to [AppAccent.green] when [id] is unknown or null.
  static AppAccent fromId(String? id) {
    if (id == null) return AppAccent.green;

    return AppAccent.values.firstWhere(
      (accent) => accent.id == id,
      orElse: () => AppAccent.green,
    );
  }

  /// Serializes this accent for storage.
  String toJson() => id;

  /// Deserializes an accent from stored JSON.
  static AppAccent fromJson(dynamic json) => fromId(json?.toString());
}
