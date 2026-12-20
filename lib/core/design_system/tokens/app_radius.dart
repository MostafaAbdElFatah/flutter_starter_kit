// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// ============================================================================
///                                 AppRadius
/// ============================================================================
///
/// The corner-radius scale, delivered as a color-free [ThemeExtension].
///
/// Stores the raw radii as scalars and exposes ready-made [BorderRadius] getters
/// so widgets never hardcode a `BorderRadius.circular(...)`. Access via
/// `context.radius`.
///
/// Example usage:
/// ```dart
/// Container(
///   decoration: BoxDecoration(borderRadius: context.radius.cardRadius),
/// );
/// ```
class AppRadius extends ThemeExtension<AppRadius> {
  /// Small radius (`8`).
  final double small;

  /// Medium radius (`12`).
  final double medium;

  /// Large radius (`16`).
  final double large;

  /// Extra-large radius (`20`).
  final double xl;

  /// Double-extra-large radius (`24`).
  final double xxl;

  /// Fully-rounded / pill radius (`999`).
  final double pill;

  /// Dialog corner radius (`20`).
  final double dialog;

  /// Bottom-sheet top-corner radius (`24`).
  final double bottomSheet;

  /// Card corner radius (`12`).
  final double card;

  /// Creates a radius scale. Prefer [AppRadius.standard].
  const AppRadius({
    required this.small,
    required this.medium,
    required this.large,
    required this.xl,
    required this.xxl,
    required this.pill,
    required this.dialog,
    required this.bottomSheet,
    required this.card,
  });

  /// The canonical SaudiGuide radius scale.
  static const AppRadius standard = AppRadius(
    small: 8,
    medium: 12,
    large: 16,
    xl: 20,
    xxl: 24,
    pill: 999,
    dialog: 20,
    bottomSheet: 24,
    card: 12,
  );

  // --------------------------------------------------------------------------
  //          BorderRadius convenience getters
  // --------------------------------------------------------------------------

  /// `BorderRadius.circular(small)`.
  BorderRadius get smallRadius => BorderRadius.circular(small);

  /// `BorderRadius.circular(medium)`.
  BorderRadius get mediumRadius => BorderRadius.circular(medium);

  /// `BorderRadius.circular(large)`.
  BorderRadius get largeRadius => BorderRadius.circular(large);

  /// `BorderRadius.circular(xl)`.
  BorderRadius get xlRadius => BorderRadius.circular(xl);

  /// `BorderRadius.circular(xxl)`.
  BorderRadius get xxlRadius => BorderRadius.circular(xxl);

  /// `BorderRadius.circular(pill)`.
  BorderRadius get pillRadius => BorderRadius.circular(pill);

  /// `BorderRadius.circular(card)`.
  BorderRadius get cardRadius => BorderRadius.circular(card);

  /// `BorderRadius.circular(dialog)`.
  BorderRadius get dialogRadius => BorderRadius.circular(dialog);

  /// Top-only rounding used by bottom sheets.
  BorderRadius get bottomSheetRadius =>
      BorderRadius.vertical(top: Radius.circular(bottomSheet));

  @override
  AppRadius copyWith({
    double? small,
    double? medium,
    double? large,
    double? xl,
    double? xxl,
    double? pill,
    double? dialog,
    double? bottomSheet,
    double? card,
  }) {
    return AppRadius(
      small: small ?? this.small,
      medium: medium ?? this.medium,
      large: large ?? this.large,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      pill: pill ?? this.pill,
      dialog: dialog ?? this.dialog,
      bottomSheet: bottomSheet ?? this.bottomSheet,
      card: card ?? this.card,
    );
  }

  @override
  AppRadius lerp(covariant ThemeExtension<AppRadius>? other, double t) {
    if (other is! AppRadius) return this;
    return AppRadius(
      small: _lerp(small, other.small, t),
      medium: _lerp(medium, other.medium, t),
      large: _lerp(large, other.large, t),
      xl: _lerp(xl, other.xl, t),
      xxl: _lerp(xxl, other.xxl, t),
      pill: _lerp(pill, other.pill, t),
      dialog: _lerp(dialog, other.dialog, t),
      bottomSheet: _lerp(bottomSheet, other.bottomSheet, t),
      card: _lerp(card, other.card, t),
    );
  }

  /// Linear interpolation between two scalar tokens.
  double _lerp(double a, double b, double t) => a + (b - a) * t;
}
