// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Semantic colors not covered by [ColorScheme].
///
/// Avoid storing Material palette slots here — those belong in [ColorScheme].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.rumuzBackground,
    required this.rumuzBorder,
    required this.isnadBackground,
    required this.treeBorder,
    required this.highlightBackground,
    required this.pageBorder,
    required this.timelineColor,
    required this.success,
    required this.warning,
    required this.info,
  });

  final Color rumuzBackground;
  final Color rumuzBorder;
  final Color isnadBackground;
  final Color treeBorder;
  final Color highlightBackground;
  final Color pageBorder;
  final Color timelineColor;
  final Color success;
  final Color warning;
  final Color info;

  @override
  AppColors copyWith({
    Color? rumuzBackground,
    Color? rumuzBorder,
    Color? isnadBackground,
    Color? treeBorder,
    Color? highlightBackground,
    Color? pageBorder,
    Color? timelineColor,
    Color? success,
    Color? warning,
    Color? info,
  }) {
    return AppColors(
      rumuzBackground: rumuzBackground ?? this.rumuzBackground,
      rumuzBorder: rumuzBorder ?? this.rumuzBorder,
      isnadBackground: isnadBackground ?? this.isnadBackground,
      treeBorder: treeBorder ?? this.treeBorder,
      highlightBackground: highlightBackground ?? this.highlightBackground,
      pageBorder: pageBorder ?? this.pageBorder,
      timelineColor: timelineColor ?? this.timelineColor,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) return this;

    return AppColors(
      rumuzBackground: Color.lerp(rumuzBackground, other.rumuzBackground, t)!,
      rumuzBorder: Color.lerp(rumuzBorder, other.rumuzBorder, t)!,
      isnadBackground: Color.lerp(isnadBackground, other.isnadBackground, t)!,
      treeBorder: Color.lerp(treeBorder, other.treeBorder, t)!,
      highlightBackground: Color.lerp(
        highlightBackground,
        other.highlightBackground,
        t,
      )!,
      pageBorder: Color.lerp(pageBorder, other.pageBorder, t)!,
      timelineColor: Color.lerp(timelineColor, other.timelineColor, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}
