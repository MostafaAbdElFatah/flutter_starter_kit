// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// ============================================================================
///                               AppElevation
/// ============================================================================
///
/// The elevation scale, delivered as a color-free [ThemeExtension].
///
/// Centralises the `z` values used for shadows and Material tonal elevation so
/// surfaces stack consistently. Access via `context.elevation`.
///
/// Example usage:
/// ```dart
/// Material(elevation: context.elevation.card, child: ...);
/// ```
class AppElevation extends ThemeExtension<AppElevation> {
  /// Flat, on-canvas (`0`).
  final double level0;

  /// Lowest raised level (`1`).
  final double level1;

  /// Second raised level (`3`).
  final double level2;

  /// Card elevation (`1`).
  final double card;

  /// Dialog elevation (`6`).
  final double dialog;

  /// Floating action button elevation (`6`).
  final double fab;

  /// Creates an elevation scale. Prefer [AppElevation.standard].
  const AppElevation({
    required this.level0,
    required this.level1,
    required this.level2,
    required this.card,
    required this.dialog,
    required this.fab,
  });

  /// The canonical SaudiGuide elevation scale.
  static const AppElevation standard = AppElevation(
    level0: 0,
    level1: 1,
    level2: 3,
    card: 1,
    dialog: 6,
    fab: 6,
  );

  @override
  AppElevation copyWith({
    double? level0,
    double? level1,
    double? level2,
    double? card,
    double? dialog,
    double? fab,
  }) {
    return AppElevation(
      level0: level0 ?? this.level0,
      level1: level1 ?? this.level1,
      level2: level2 ?? this.level2,
      card: card ?? this.card,
      dialog: dialog ?? this.dialog,
      fab: fab ?? this.fab,
    );
  }

  @override
  AppElevation lerp(covariant ThemeExtension<AppElevation>? other, double t) {
    if (other is! AppElevation) return this;
    return AppElevation(
      level0: _lerp(level0, other.level0, t),
      level1: _lerp(level1, other.level1, t),
      level2: _lerp(level2, other.level2, t),
      card: _lerp(card, other.card, t),
      dialog: _lerp(dialog, other.dialog, t),
      fab: _lerp(fab, other.fab, t),
    );
  }

  /// Linear interpolation between two scalar tokens.
  double _lerp(double a, double b, double t) => a + (b - a) * t;
}
