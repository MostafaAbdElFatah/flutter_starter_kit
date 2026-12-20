// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// ============================================================================
///                                AppDuration
/// ============================================================================
///
/// The motion/timing scale, delivered as a color-free [ThemeExtension].
///
/// Centralises animation durations so transitions feel coherent app-wide.
/// Access via `context.duration` and never hardcode a `Duration` in a widget.
///
/// Example usage:
/// ```dart
/// AnimatedOpacity(duration: context.duration.normal, opacity: v, child: ...);
/// ```
class AppDuration extends ThemeExtension<AppDuration> {
  /// Fast, snappy motion (`150ms`) — small state changes.
  final Duration fast;

  /// Normal motion (`250ms`) — the default transition length.
  final Duration normal;

  /// Slow, deliberate motion (`400ms`) — large/entrance transitions.
  final Duration slow;

  /// Creates a duration scale. Prefer [AppDuration.standard].
  const AppDuration({
    required this.fast,
    required this.normal,
    required this.slow,
  });

  /// The canonical SaudiGuide motion scale.
  static const AppDuration standard = AppDuration(
    fast: Duration(milliseconds: 150),
    normal: Duration(milliseconds: 250),
    slow: Duration(milliseconds: 400),
  );

  @override
  AppDuration copyWith({Duration? fast, Duration? normal, Duration? slow}) {
    return AppDuration(
      fast: fast ?? this.fast,
      normal: normal ?? this.normal,
      slow: slow ?? this.slow,
    );
  }

  @override
  AppDuration lerp(covariant ThemeExtension<AppDuration>? other, double t) {
    if (other is! AppDuration) return this;
    return AppDuration(
      fast: _lerp(fast, other.fast, t),
      normal: _lerp(normal, other.normal, t),
      slow: _lerp(slow, other.slow, t),
    );
  }

  /// Linear interpolation between two durations at microsecond resolution.
  Duration _lerp(Duration a, Duration b, double t) {
    final micros =
        (a.inMicroseconds + (b.inMicroseconds - a.inMicroseconds) * t).round();
    return Duration(microseconds: micros);
  }
}
