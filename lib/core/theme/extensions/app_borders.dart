// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Border color and width tokens for custom components.
@immutable
class AppBorders extends ThemeExtension<AppBorders> {
  const AppBorders({
    required this.primaryBorder,
    required this.secondaryBorder,
    required this.dashedBorder,
    required this.chipBorder,
    required this.treeBorder,
    required this.primaryWidth,
    required this.secondaryWidth,
    required this.dashedWidth,
  });

  final Color primaryBorder;
  final Color secondaryBorder;
  final Color dashedBorder;
  final Color chipBorder;
  final Color treeBorder;
  final double primaryWidth;
  final double secondaryWidth;
  final double dashedWidth;

  /// Primary border side using theme tokens.
  BorderSide get primarySide =>
      BorderSide(color: primaryBorder, width: primaryWidth);

  /// Secondary border side using theme tokens.
  BorderSide get secondarySide =>
      BorderSide(color: secondaryBorder, width: secondaryWidth);

  @override
  AppBorders copyWith({
    Color? primaryBorder,
    Color? secondaryBorder,
    Color? dashedBorder,
    Color? chipBorder,
    Color? treeBorder,
    double? primaryWidth,
    double? secondaryWidth,
    double? dashedWidth,
  }) {
    return AppBorders(
      primaryBorder: primaryBorder ?? this.primaryBorder,
      secondaryBorder: secondaryBorder ?? this.secondaryBorder,
      dashedBorder: dashedBorder ?? this.dashedBorder,
      chipBorder: chipBorder ?? this.chipBorder,
      treeBorder: treeBorder ?? this.treeBorder,
      primaryWidth: primaryWidth ?? this.primaryWidth,
      secondaryWidth: secondaryWidth ?? this.secondaryWidth,
      dashedWidth: dashedWidth ?? this.dashedWidth,
    );
  }

  @override
  AppBorders lerp(AppBorders? other, double t) {
    if (other is! AppBorders) return this;

    return AppBorders(
      primaryBorder: Color.lerp(primaryBorder, other.primaryBorder, t)!,
      secondaryBorder: Color.lerp(secondaryBorder, other.secondaryBorder, t)!,
      dashedBorder: Color.lerp(dashedBorder, other.dashedBorder, t)!,
      chipBorder: Color.lerp(chipBorder, other.chipBorder, t)!,
      treeBorder: Color.lerp(treeBorder, other.treeBorder, t)!,
      primaryWidth: _lerpDouble(primaryWidth, other.primaryWidth, t),
      secondaryWidth: _lerpDouble(secondaryWidth, other.secondaryWidth, t),
      dashedWidth: _lerpDouble(dashedWidth, other.dashedWidth, t),
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}
