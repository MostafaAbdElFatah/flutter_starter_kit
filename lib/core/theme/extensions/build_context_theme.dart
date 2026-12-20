// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_borders.dart';
import 'app_colors.dart';
import 'app_elevation.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_surfaces.dart';
import 'app_typography.dart';

/// Ergonomic [BuildContext] accessors for the application theme system.
///
/// Avoids repeatedly calling `Theme.of(context).extension<T>()`.
extension BuildContextTheme on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colorScheme => theme.colorScheme;

  TextTheme get textTheme => theme.textTheme;

  AppColors get colors => _extension<AppColors>();

  AppSurfaces get surfaces => _extension<AppSurfaces>();

  AppBorders get borders => _extension<AppBorders>();

  AppSpacing get spacing => _extension<AppSpacing>();

  AppRadius get radius => _extension<AppRadius>();

  AppElevation get elevation => _extension<AppElevation>();

  AppTypography get typography => _extension<AppTypography>();

  T _extension<T>() {
    final extension = theme.extension<T>();
    assert(
      extension != null,
      '$T is missing from ThemeData.extensions. '
      'Ensure AppThemeBuilder registers all extensions.',
    );
    return extension!;
  }
}
