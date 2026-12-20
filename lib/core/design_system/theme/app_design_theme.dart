// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../tokens/app_color_tokens.dart';
import '../tokens/app_duration.dart';
import '../tokens/app_elevation.dart';
import '../tokens/app_opacity.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../typography/app_text_styles.dart';
import 'app_colors.dart';
import 'app_component_themes.dart';
import 'app_control_themes.dart';

/// ============================================================================
///                               AppDesignTheme
/// ============================================================================
///
/// Layer 2 — Theme assembly. The *only* place that builds a [ThemeData].
///
/// For each brightness it:
///  1. picks the semantic [AppColors] instance,
///  2. mirrors the roles Material understands into a [ColorScheme],
///  3. projects [AppTextStyles] onto the Material [TextTheme] (inking it with
///     `textPrimary` via `apply` — styles themselves stay color-free),
///  4. wires every component theme ([AppComponentThemes] / [AppControlThemes]),
///  5. registers the semantic colors, type scale and token scales as
///     [ThemeExtension]s so `context.colors` / `context.textStyles` /
///     `context.spacing` work everywhere.
///
/// Example usage:
/// ```dart
/// MaterialApp(
///   theme: AppDesignTheme.light,
///   darkTheme: AppDesignTheme.dark,
///   themeMode: ThemeMode.system,
/// );
/// ```
abstract final class AppDesignTheme {
  const AppDesignTheme._();

  static ThemeData get light => _build(Brightness.light, AppColors.light);

  static ThemeData get dark => _build(Brightness.light, AppColors.light);
  //_build(Brightness.dark, AppColors.dark);

  // ==========================================================================
  //          Assembly
  // ==========================================================================

  static ThemeData _build(Brightness brightness, AppColors colors) {
    const styles = AppTextStyles.standard;
    const radius = AppRadius.standard;
    const elevation = AppElevation.standard;
    const opacity = AppOpacity.standard;

    final isDark = brightness == Brightness.dark;

    final surfaces = AppComponentThemes(
      colors: colors,
      radius: radius,
      elevation: elevation,
      styles: styles,
    );
    final controls = AppControlThemes(
      colors: colors,
      radius: radius,
      opacity: opacity,
      styles: styles,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: _colorScheme(brightness, colors, isDark),
      fontFamily: styles.body.fontFamily,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.surface,
      dividerColor: colors.divider,
      disabledColor: colors.disabled,
      splashColor: colors.overlay,
      highlightColor: isDark ? AppColorTokens.white04 : AppColorTokens.black04,

      // Ink the color-free scale with the theme's primary text color; roles
      // that need another color get it at the call site from context.colors.
      textTheme: styles.toTextTheme().apply(
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),

      extensions: <ThemeExtension<dynamic>>[
        colors,
        styles,
        AppSpacing.standard,
        radius,
        elevation,
        opacity,
        AppDuration.standard,
      ],

      // Surfaces & structure.
      appBarTheme: surfaces.appBar,
      navigationBarTheme: surfaces.navigationBar,
      bottomSheetTheme: surfaces.bottomSheet,
      dialogTheme: surfaces.dialog,
      cardTheme: surfaces.card,
      popupMenuTheme: surfaces.popupMenu,
      inputDecorationTheme: surfaces.input,
      dividerTheme: surfaces.divider,
      progressIndicatorTheme: surfaces.progressIndicator,
      iconTheme: surfaces.icon,
      tooltipTheme: surfaces.tooltip,
      snackBarTheme: surfaces.snackBar,
      textSelectionTheme: surfaces.textSelection,
      scrollbarTheme: surfaces.scrollbar,
      floatingActionButtonTheme: surfaces.fab,

      // Interactive controls.
      elevatedButtonTheme: controls.elevatedButton,
      filledButtonTheme: controls.filledButton,
      outlinedButtonTheme: controls.outlinedButton,
      textButtonTheme: controls.textButton,
      chipTheme: controls.chip,
      checkboxTheme: controls.checkbox,
      radioTheme: controls.radio,
      switchTheme: controls.switchTheme,
      sliderTheme: controls.slider,
    );
  }

  /// Derives the M3 [ColorScheme] from the semantic colors.
  ///
  /// A harmonised scheme is seeded from the accent, then the slots the design
  /// system pins explicitly are overridden so scheme and [AppColors] never
  /// disagree.
  static ColorScheme _colorScheme(
    Brightness brightness,
    AppColors colors,
    bool isDark,
  ) {
    return ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: brightness,
    ).copyWith(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.secondary,
      onSecondary: colors.onPrimary,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      error: colors.error,
      onError: colors.onPrimary,
      outline: colors.border,
      outlineVariant: colors.divider,
      scrim: isDark ? AppColorTokens.white54 : AppColorTokens.black54,
      shadow: AppColorTokens.black,
    );
  }
}
