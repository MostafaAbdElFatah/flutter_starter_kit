// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// ============================================================================
///                                AppOpacity
/// ============================================================================
///
/// The interaction-opacity scale, delivered as a color-free [ThemeExtension].
///
/// These are the standard Material state-layer opacities. They are *opacity
/// fractions* (0–1), not colors: apply them to an existing color (usually the
/// accent or on-surface ink) to produce a state layer. Access via
/// `context.opacity`.
///
/// Example usage:
/// ```dart
/// color: context.colorScheme.primary.withValues(alpha: context.opacity.pressed);
/// ```
class AppOpacity extends ThemeExtension<AppOpacity> {
  /// Opacity applied to disabled content (`0.38`).
  final double disabled;

  /// Hover state-layer opacity (`0.08`).
  final double hover;

  /// Pressed state-layer opacity (`0.12`).
  final double pressed;

  /// Dragged state-layer opacity (`0.16`).
  final double dragged;

  /// Creates an opacity scale. Prefer [AppOpacity.standard].
  const AppOpacity({
    required this.disabled,
    required this.hover,
    required this.pressed,
    required this.dragged,
  });

  /// The canonical Material state-layer opacities.
  static const AppOpacity standard = AppOpacity(
    disabled: 0.38,
    hover: 0.08,
    pressed: 0.12,
    dragged: 0.16,
  );

  @override
  AppOpacity copyWith({
    double? disabled,
    double? hover,
    double? pressed,
    double? dragged,
  }) {
    return AppOpacity(
      disabled: disabled ?? this.disabled,
      hover: hover ?? this.hover,
      pressed: pressed ?? this.pressed,
      dragged: dragged ?? this.dragged,
    );
  }

  @override
  AppOpacity lerp(covariant ThemeExtension<AppOpacity>? other, double t) {
    if (other is! AppOpacity) return this;
    return AppOpacity(
      disabled: _lerp(disabled, other.disabled, t),
      hover: _lerp(hover, other.hover, t),
      pressed: _lerp(pressed, other.pressed, t),
      dragged: _lerp(dragged, other.dragged, t),
    );
  }

  /// Linear interpolation between two scalar tokens.
  double _lerp(double a, double b, double t) => a + (b - a) * t;
}
