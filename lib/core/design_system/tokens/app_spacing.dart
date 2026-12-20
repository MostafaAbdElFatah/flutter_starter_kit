// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// ============================================================================
///                                AppSpacing
/// ============================================================================
///
/// The spacing scale, delivered as a color-free [ThemeExtension].
///
/// A single, geometric-ish scale keeps padding, gaps and margins consistent and
/// removes magic pixel values from widgets. Reach for these via `context.spacing`
/// instead of hardcoding an `EdgeInsets` or `SizedBox` size.
///
/// Example usage:
/// ```dart
/// Padding(
///   padding: EdgeInsets.all(context.spacing.md),
///   child: SizedBox(height: context.spacing.sm),
/// );
/// ```
class AppSpacing extends ThemeExtension<AppSpacing> {
  /// No space (`0`).
  final double none;

  /// Extra-small space (`4`).
  final double xs;

  /// Small space (`8`).
  final double sm;

  /// Medium space (`12`) — the default gutter.
  final double md;

  /// Large space (`16`).
  final double lg;

  /// Extra-large space (`20`).
  final double xl;

  /// Double-extra-large space (`24`).
  final double xxl;

  /// Triple-extra-large space (`32`).
  final double xxxl;

  /// Creates a spacing scale. Prefer [AppSpacing.standard].
  const AppSpacing({
    required this.none,
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.xxxl,
  });

  /// The canonical SaudiGuide spacing scale.
  static const AppSpacing standard = AppSpacing(
    none: 0,
    xs: 4,
    sm: 8,
    md: 12,
    lg: 16,
    xl: 20,
    xxl: 24,
    xxxl: 32,
  );

  @override
  AppSpacing copyWith({
    double? none,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? xxxl,
  }) {
    return AppSpacing(
      none: none ?? this.none,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      xxxl: xxxl ?? this.xxxl,
    );
  }

  @override
  AppSpacing lerp(covariant ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      none: _lerp(none, other.none, t),
      xs: _lerp(xs, other.xs, t),
      sm: _lerp(sm, other.sm, t),
      md: _lerp(md, other.md, t),
      lg: _lerp(lg, other.lg, t),
      xl: _lerp(xl, other.xl, t),
      xxl: _lerp(xxl, other.xxl, t),
      xxxl: _lerp(xxxl, other.xxxl, t),
    );
  }

  /// Linear interpolation between two scalar tokens.
  double _lerp(double a, double b, double t) => a + (b - a) * t;
}
