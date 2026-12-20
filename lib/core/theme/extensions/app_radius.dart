// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Border radius tokens used across the application.
@immutable
class AppRadius extends ThemeExtension<AppRadius> {
  const AppRadius({
    required this.none,
    required this.small,
    required this.medium,
    required this.large,
    required this.pill,
    required this.card,
    required this.dialog,
    required this.bottomSheet,
  });

  final double none;
  final double small;
  final double medium;
  final double large;
  final double pill;
  final double card;
  final double dialog;
  final double bottomSheet;

  /// Shared radius scale for all themes.
  static const standard = AppRadius(
    none: 0,
    small: 4,
    medium: 8,
    large: 12,
    pill: 999,
    card: 12,
    dialog: 16,
    bottomSheet: 20,
  );

  BorderRadius get smallBorder => BorderRadius.circular(small);
  BorderRadius get mediumBorder => BorderRadius.circular(medium);
  BorderRadius get largeBorder => BorderRadius.circular(large);
  BorderRadius get pillBorder => BorderRadius.circular(pill);
  BorderRadius get cardBorder => BorderRadius.circular(card);
  BorderRadius get dialogBorder => BorderRadius.circular(dialog);
  BorderRadius get bottomSheetBorder =>
      BorderRadius.vertical(top: Radius.circular(bottomSheet));

  @override
  AppRadius copyWith({
    double? none,
    double? small,
    double? medium,
    double? large,
    double? pill,
    double? card,
    double? dialog,
    double? bottomSheet,
  }) {
    return AppRadius(
      none: none ?? this.none,
      small: small ?? this.small,
      medium: medium ?? this.medium,
      large: large ?? this.large,
      pill: pill ?? this.pill,
      card: card ?? this.card,
      dialog: dialog ?? this.dialog,
      bottomSheet: bottomSheet ?? this.bottomSheet,
    );
  }

  @override
  AppRadius lerp(AppRadius? other, double t) {
    if (other is! AppRadius) return this;

    return AppRadius(
      none: _lerpDouble(none, other.none, t),
      small: _lerpDouble(small, other.small, t),
      medium: _lerpDouble(medium, other.medium, t),
      large: _lerpDouble(large, other.large, t),
      pill: _lerpDouble(pill, other.pill, t),
      card: _lerpDouble(card, other.card, t),
      dialog: _lerpDouble(dialog, other.dialog, t),
      bottomSheet: _lerpDouble(bottomSheet, other.bottomSheet, t),
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}
