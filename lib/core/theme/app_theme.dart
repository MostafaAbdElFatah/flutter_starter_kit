// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_theme_builder.dart';
import 'enums/app_accent.dart';

/// Public entry point for the application theme system.
///
/// Delegates all theme construction to [AppThemeBuilder] and never
/// contains hardcoded colors or magic numbers.
abstract final class AppTheme {
  AppTheme._();

  /// Default accent used when none is specified.
  static const AppAccent defaultAccent = AppAccent.green;

  /// All accent colors available for runtime switching.
  static List<AppAccent> get availableAccents => AppAccent.values;

  /// Builds the light [ThemeData] for the given [accent].
  static ThemeData lightTheme({AppAccent accent = defaultAccent}) {
    return AppThemeBuilder.buildLightTheme(accent: accent);
  }

  /// Builds the dark [ThemeData] for the given [accent].
  static ThemeData darkTheme({AppAccent accent = defaultAccent}) {
    return AppThemeBuilder.buildDarkTheme(accent: accent);
  }

  /// Builds both themes for the given [accent].
  ///
  /// Useful when persisting accent preference and rebuilding the app theme.
  static ({ThemeData light, ThemeData dark}) themesForAccent(AppAccent accent) {
    return (light: lightTheme(accent: accent), dark: darkTheme(accent: accent));
  }

  /// Resolves an accent from persisted storage and builds matching themes.
  static ({ThemeData light, ThemeData dark}) themesFromPersistedId(String? id) {
    final accent = AppAccent.fromId(id);
    return themesForAccent(accent);
  }

  /// Returns the [AppAccent] currently applied in [themeData], if detectable.
  ///
  /// Compares [ColorScheme.primary] against known accent colors.
  static AppAccent? accentFromTheme(ThemeData themeData) {
    final primary = themeData.colorScheme.primary;

    for (final accent in AppAccent.values) {
      if (primary.toARGB32() == accent.color.toARGB32()) {
        return accent;
      }
    }

    return null;
  }
}
