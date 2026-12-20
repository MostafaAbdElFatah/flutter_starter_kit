// Third-party packages still target flutter/material.dart and flutter/cupertino.dart types rather than standalone UI packages.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';

import '../assets/fonts.dart';
import 'enums/app_accent.dart';
import 'extensions/app_borders.dart';
import 'extensions/app_colors.dart';
import 'extensions/app_elevation.dart';
import 'extensions/app_radius.dart';
import 'extensions/app_spacing.dart';
import 'extensions/app_surfaces.dart';
import 'extensions/app_typography.dart';
import 'palette/brand_colors.dart';
import 'palette/dark_palette.dart';
import 'palette/light_palette.dart';

/// Composes [ThemeData] from palette tokens and [ThemeExtension]s.
///
/// Does not own color definitions — all values come from [LightPalette],
/// [DarkPalette], and [BrandColors].
abstract final class AppThemeBuilder {
  AppThemeBuilder._();

  /// Builds the light [ThemeData] for the given [accent].
  static ThemeData buildLightTheme({AppAccent accent = AppAccent.green}) {
    return _buildTheme(
      brightness: Brightness.light,
      accent: accent,
      background: LightPalette.background,
      surface: LightPalette.surface,
      surfaceContainer: LightPalette.surfaceContainer,
      surfaceContainerHigh: LightPalette.surfaceContainerHigh,
      surfaceContainerHighest: LightPalette.surfaceContainerHighest,
      surfaceMuted: LightPalette.surfaceMuted,
      border: LightPalette.border,
      borderStrong: LightPalette.borderStrong,
      divider: LightPalette.divider,
      outline: LightPalette.outline,
      outlineVariant: LightPalette.outlineVariant,
      textPrimary: LightPalette.textPrimary,
      textSecondary: LightPalette.textSecondary,
      textTertiary: LightPalette.textTertiary,
      textDisabled: LightPalette.textDisabled,
      success: LightPalette.success,
      warning: LightPalette.warning,
      error: LightPalette.error,
      info: LightPalette.info,
      inverseSurface: LightPalette.inverseSurface,
      onInverseSurface: LightPalette.onInverseSurface,
      scrim: LightPalette.scrim,
      shadow: LightPalette.shadow,
    );
  }

  /// Builds the dark [ThemeData] for the given [accent].
  static ThemeData buildDarkTheme({AppAccent accent = AppAccent.green}) {
    return _buildTheme(
      brightness: Brightness.dark,
      accent: accent,
      background: DarkPalette.background,
      surface: DarkPalette.surface,
      surfaceContainer: DarkPalette.surfaceContainer,
      surfaceContainerHigh: DarkPalette.surfaceContainerHigh,
      surfaceContainerHighest: DarkPalette.surfaceContainerHighest,
      surfaceMuted: DarkPalette.surfaceMuted,
      border: DarkPalette.border,
      borderStrong: DarkPalette.borderStrong,
      divider: DarkPalette.divider,
      outline: DarkPalette.outline,
      outlineVariant: DarkPalette.outlineVariant,
      textPrimary: DarkPalette.textPrimary,
      textSecondary: DarkPalette.textSecondary,
      textTertiary: DarkPalette.textTertiary,
      textDisabled: DarkPalette.textDisabled,
      success: DarkPalette.success,
      warning: DarkPalette.warning,
      error: DarkPalette.error,
      info: DarkPalette.info,
      inverseSurface: DarkPalette.inverseSurface,
      onInverseSurface: DarkPalette.onInverseSurface,
      scrim: DarkPalette.scrim,
      shadow: DarkPalette.shadow,
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppAccent accent,
    required Color background,
    required Color surface,
    required Color surfaceContainer,
    required Color surfaceContainerHigh,
    required Color surfaceContainerHighest,
    required Color surfaceMuted,
    required Color border,
    required Color borderStrong,
    required Color divider,
    required Color outline,
    required Color outlineVariant,
    required Color textPrimary,
    required Color textSecondary,
    required Color textTertiary,
    required Color textDisabled,
    required Color success,
    required Color warning,
    required Color error,
    required Color info,
    required Color inverseSurface,
    required Color onInverseSurface,
    required Color scrim,
    required Color shadow,
  }) {
    final isDark = brightness == Brightness.dark;
    final spacing = AppSpacing.standard;
    final radius = AppRadius.standard;
    final elevation = AppElevation.standard;

    final colorScheme = _buildColorScheme(
      brightness: brightness,
      accent: accent,
      background: background,
      surface: surface,
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh,
      surfaceContainerHighest: surfaceContainerHighest,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textDisabled: textDisabled,
      error: error,
      outline: outline,
      outlineVariant: outlineVariant,
      inverseSurface: inverseSurface,
      onInverseSurface: onInverseSurface,
      scrim: scrim,
      shadow: shadow,
    );

    final textTheme = _buildTextTheme(
      colorScheme: colorScheme,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textTertiary: textTertiary,
    );

    final extensions = _buildExtensions(
      isDark: isDark,
      background: background,
      surface: surface,
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh,
      border: border,
      borderStrong: borderStrong,
      success: success,
      warning: warning,
      info: info,
      textTheme: textTheme,
      spacing: spacing,
      radius: radius,
      elevation: elevation,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      fontFamily: FontFamily.primary.name,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      dividerColor: divider,
      disabledColor: textDisabled,
      splashColor: BrandColors.splashColor.withValues(alpha: 0.12),
      highlightColor: accent.color.withValues(alpha: 0.08),
      extensions: extensions,
      appBarTheme: _appBarTheme(
        background: background,
        foreground: textPrimary,
        elevation: elevation,
      ),
      cardTheme: _cardTheme(
        background: surface,
        border: border,
        radius: radius,
        elevation: elevation,
      ),
      inputDecorationTheme: _inputDecorationTheme(
        fillColor: surfaceContainer,
        hintColor: textTertiary,
        labelColor: textSecondary,
        errorColor: error,
        borderColor: outline,
        focusedBorderColor: accent.color,
        radius: radius,
        spacing: spacing,
      ),
      filledButtonTheme: _filledButtonTheme(
        accent: accent,
        radius: radius,
        spacing: spacing,
      ),
      elevatedButtonTheme: _elevatedButtonTheme(
        accent: accent,
        radius: radius,
        spacing: spacing,
        elevation: elevation,
      ),
      outlinedButtonTheme: _outlinedButtonTheme(
        accent: accent,
        radius: radius,
        spacing: spacing,
        borderColor: outline,
      ),
      textButtonTheme: _textButtonTheme(
        accent: accent,
        radius: radius,
        spacing: spacing,
      ),
      navigationBarTheme: _navigationBarTheme(
        background: surface,
        indicator: accent.color.withValues(alpha: isDark ? 0.24 : 0.12),
        selected: accent.color,
        unselected: textSecondary,
        elevation: elevation,
      ),
      bottomSheetTheme: _bottomSheetTheme(
        background: surface,
        radius: radius,
        elevation: elevation,
      ),
      dialogTheme: _dialogTheme(
        background: surface,
        radius: radius,
        elevation: elevation,
        textPrimary: textPrimary,
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 1),
      chipTheme: _chipTheme(
        background: surfaceContainer,
        selected: accent.color.withValues(alpha: isDark ? 0.24 : 0.12),
        border: border,
        label: textPrimary,
        radius: radius,
        spacing: spacing,
      ),
      switchTheme: _switchTheme(
        accent: accent,
        trackOff: surfaceMuted,
        borderOff: borderStrong,
      ),
      checkboxTheme: _checkboxTheme(
        accent: accent,
        border: borderStrong,
        radius: radius,
      ),
      radioTheme: _radioTheme(accent: accent),
      sliderTheme: _sliderTheme(accent: accent, inactive: surfaceMuted),
      iconTheme: IconThemeData(color: textPrimary, size: 24),
      primaryIconTheme: IconThemeData(color: accent.color, size: 24),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent.color,
        linearTrackColor: surfaceMuted,
        circularTrackColor: surfaceMuted,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent.color,
        selectionColor: accent.color.withValues(alpha: 0.3),
        selectionHandleColor: accent.color,
      ),
      snackBarTheme: _snackBarTheme(
        background: inverseSurface,
        content: onInverseSurface,
        action: accent.color,
        radius: radius,
        spacing: spacing,
      ),
      tooltipTheme: _tooltipTheme(
        background: inverseSurface,
        foreground: onInverseSurface,
        radius: radius,
        spacing: spacing,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent.color,
        foregroundColor: BrandColors.white,
        elevation: elevation.fab,
        shape: RoundedRectangleBorder(borderRadius: radius.largeBorder),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        textColor: textPrimary,
        contentPadding: spacing.symmetric(
          horizontal: spacing.lg,
          vertical: spacing.sm,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: accent.color,
        unselectedLabelColor: textSecondary,
        indicatorColor: accent.color,
        dividerColor: divider,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent.color,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: elevation.level2,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: surface,
        elevation: elevation.level2,
        shape: RoundedRectangleBorder(borderRadius: radius.mediumBorder),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        elevation: elevation.level2,
        shape: RoundedRectangleBorder(borderRadius: radius.mediumBorder),
        textStyle: textTheme.bodyMedium,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: error,
        textColor: BrandColors.white,
      ),
      bannerTheme: MaterialBannerThemeData(
        backgroundColor: surfaceContainer,
        contentTextStyle: textTheme.bodyMedium,
        elevation: elevation.level1,
      ),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: textTheme.titleSmall?.copyWith(
          color: textSecondary,
          fontWeight: FontWeights.semiBold.weight,
        ),
        dataTextStyle: textTheme.bodyMedium,
        dividerThickness: 1,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(surface),
          elevation: WidgetStatePropertyAll(elevation.level2),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: radius.mediumBorder),
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  // ── ColorScheme ─────────────────────────────────────────────────────────

  static ColorScheme _buildColorScheme({
    required Brightness brightness,
    required AppAccent accent,
    required Color background,
    required Color surface,
    required Color surfaceContainer,
    required Color surfaceContainerHigh,
    required Color surfaceContainerHighest,
    required Color textPrimary,
    required Color textSecondary,
    required Color textDisabled,
    required Color error,
    required Color outline,
    required Color outlineVariant,
    required Color inverseSurface,
    required Color onInverseSurface,
    required Color scrim,
    required Color shadow,
  }) {
    final base = ColorScheme.fromSeed(
      seedColor: accent.color,
      brightness: brightness,
    );

    return base.copyWith(
      primary: accent.color,
      onPrimary: BrandColors.white,
      primaryContainer: Color.alphaBlend(
        accent.color.withValues(
          alpha: brightness == Brightness.light ? 0.12 : 0.24,
        ),
        surface,
      ),
      onPrimaryContainer: accent.color,
      secondary: BrandColors.successGreen,
      onSecondary: BrandColors.white,
      secondaryContainer: Color.alphaBlend(
        BrandColors.successGreen.withValues(alpha: 0.12),
        surface,
      ),
      onSecondaryContainer: BrandColors.successGreen,
      tertiary: BrandColors.brandGold,
      onTertiary: BrandColors.black,
      error: error,
      onError: BrandColors.white,
      errorContainer: Color.alphaBlend(error.withValues(alpha: 0.12), surface),
      onErrorContainer: error,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: outline,
      outlineVariant: outlineVariant,
      shadow: shadow,
      scrim: scrim,
      inverseSurface: inverseSurface,
      onInverseSurface: onInverseSurface,
      inversePrimary: accent.color,
      surfaceContainerHighest: surfaceContainerHighest,
      surfaceContainerHigh: surfaceContainerHigh,
      surfaceContainer: surfaceContainer,
      surfaceContainerLow: background,
      surfaceContainerLowest: background,
    );
  }

  // ── TextTheme ───────────────────────────────────────────────────────────

  static TextTheme _buildTextTheme({
    required ColorScheme colorScheme,
    required Color textPrimary,
    required Color textSecondary,
    required Color textTertiary,
  }) {
    final base = Typography.material2021().englishLike;
    final fontFamily = FontFamily.primary.name;

    TextStyle styled(TextStyle? style, {Color? color, FontWeight? weight}) {
      return (style ?? const TextStyle()).copyWith(
        fontFamily: fontFamily,
        color: color ?? textPrimary,
        fontWeight: weight,
      );
    }

    return base
        .copyWith(
          displayLarge: styled(
            base.displayLarge,
            weight: FontWeights.regular.weight,
          ),
          displayMedium: styled(
            base.displayMedium,
            weight: FontWeights.regular.weight,
          ),
          displaySmall: styled(
            base.displaySmall,
            weight: FontWeights.regular.weight,
          ),
          headlineLarge: styled(
            base.headlineLarge,
            weight: FontWeights.semiBold.weight,
          ),
          headlineMedium: styled(
            base.headlineMedium,
            weight: FontWeights.semiBold.weight,
          ),
          headlineSmall: styled(
            base.headlineSmall,
            weight: FontWeights.semiBold.weight,
          ),
          titleLarge: styled(
            base.titleLarge,
            weight: FontWeights.medium.weight,
          ),
          titleMedium: styled(
            base.titleMedium,
            weight: FontWeights.medium.weight,
          ),
          titleSmall: styled(
            base.titleSmall,
            weight: FontWeights.medium.weight,
          ),
          bodyLarge: styled(base.bodyLarge, color: textPrimary),
          bodyMedium: styled(base.bodyMedium, color: textPrimary),
          bodySmall: styled(base.bodySmall, color: textSecondary),
          labelLarge: styled(
            base.labelLarge,
            weight: FontWeights.medium.weight,
          ),
          labelMedium: styled(
            base.labelMedium,
            weight: FontWeights.medium.weight,
          ),
          labelSmall: styled(base.labelSmall, color: textTertiary),
        )
        .apply(bodyColor: textPrimary, displayColor: textPrimary);
  }

  // ── ThemeExtensions ─────────────────────────────────────────────────────

  static List<ThemeExtension<dynamic>> _buildExtensions({
    required bool isDark,
    required Color background,
    required Color surface,
    required Color surfaceContainer,
    required Color surfaceContainerHigh,
    required Color border,
    required Color borderStrong,
    required Color success,
    required Color warning,
    required Color info,
    required TextTheme textTheme,
    required AppSpacing spacing,
    required AppRadius radius,
    required AppElevation elevation,
  }) {
    final highlightAlpha = isDark ? 0.16 : 0.08;

    return [
      AppColors(
        rumuzBackground: surfaceContainer,
        rumuzBorder: border,
        isnadBackground: surfaceContainerHigh,
        treeBorder: borderStrong,
        highlightBackground: Color.alphaBlend(
          BrandColors.accentGreen.withValues(alpha: highlightAlpha),
          surface,
        ),
        pageBorder: border,
        timelineColor: borderStrong,
        success: success,
        warning: warning,
        info: info,
      ),
      AppSurfaces(
        pageBackground: background,
        sheetBackground: surface,
        cardBackground: surface,
        rowBackground: surfaceContainer,
        navigationBackground: surface,
        menuBackground: surface,
      ),
      AppBorders(
        primaryBorder: border,
        secondaryBorder: borderStrong,
        dashedBorder: border,
        chipBorder: border,
        treeBorder: borderStrong,
        primaryWidth: 1,
        secondaryWidth: 1.5,
        dashedWidth: 1,
      ),
      spacing,
      radius,
      elevation,
      appTypographyFromTextTheme(textTheme),
    ];
  }

  // ── Component themes ────────────────────────────────────────────────────

  static AppBarTheme _appBarTheme({
    required Color background,
    required Color foreground,
    required AppElevation elevation,
  }) {
    return AppBarTheme(
      backgroundColor: background,
      foregroundColor: foreground,
      elevation: elevation.appBar,
      scrolledUnderElevation: elevation.level1,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: background.computeLuminance() > 0.5
            ? Brightness.dark
            : Brightness.light,
        statusBarBrightness: background.computeLuminance() > 0.5
            ? Brightness.light
            : Brightness.dark,
      ),
    );
  }

  static CardThemeData _cardTheme({
    required Color background,
    required Color border,
    required AppRadius radius,
    required AppElevation elevation,
  }) {
    return CardThemeData(
      color: background,
      elevation: elevation.card,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius.cardBorder,
        side: BorderSide(color: border.withValues(alpha: 0.5)),
      ),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
    );
  }

  static InputDecorationTheme _inputDecorationTheme({
    required Color fillColor,
    required Color hintColor,
    required Color labelColor,
    required Color errorColor,
    required Color borderColor,
    required Color focusedBorderColor,
    required AppRadius radius,
    required AppSpacing spacing,
  }) {
    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: radius.mediumBorder,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      contentPadding: spacing.symmetric(
        horizontal: spacing.lg,
        vertical: spacing.md,
      ),
      hintStyle: TextStyle(color: hintColor),
      labelStyle: TextStyle(color: labelColor),
      errorStyle: TextStyle(color: errorColor),
      border: border(borderColor),
      enabledBorder: border(borderColor),
      disabledBorder: border(borderColor.withValues(alpha: 0.5)),
      focusedBorder: border(focusedBorderColor, width: 1.5),
      errorBorder: border(errorColor),
      focusedErrorBorder: border(errorColor, width: 1.5),
    );
  }

  static FilledButtonThemeData _filledButtonTheme({
    required AppAccent accent,
    required AppRadius radius,
    required AppSpacing spacing,
  }) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent.color,
        foregroundColor: BrandColors.white,
        disabledBackgroundColor: accent.color.withValues(alpha: 0.38),
        disabledForegroundColor: BrandColors.white.withValues(alpha: 0.38),
        padding: spacing.symmetric(
          horizontal: spacing.xl,
          vertical: spacing.md,
        ),
        shape: RoundedRectangleBorder(borderRadius: radius.mediumBorder),
        textStyle: TextStyle(
          fontFamily: FontFamily.primary.name,
          fontWeight: FontWeights.semiBold.weight,
          fontSize: 14,
        ),
      ),
    );
  }

  static ElevatedButtonThemeData _elevatedButtonTheme({
    required AppAccent accent,
    required AppRadius radius,
    required AppSpacing spacing,
    required AppElevation elevation,
  }) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accent.color,
        foregroundColor: BrandColors.white,
        disabledBackgroundColor: accent.color.withValues(alpha: 0.38),
        disabledForegroundColor: BrandColors.white.withValues(alpha: 0.38),
        elevation: elevation.level1,
        padding: spacing.symmetric(
          horizontal: spacing.xl,
          vertical: spacing.md,
        ),
        shape: RoundedRectangleBorder(borderRadius: radius.mediumBorder),
        textStyle: TextStyle(
          fontFamily: FontFamily.primary.name,
          fontWeight: FontWeights.semiBold.weight,
          fontSize: 14,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButtonTheme({
    required AppAccent accent,
    required AppRadius radius,
    required AppSpacing spacing,
    required Color borderColor,
  }) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accent.color,
        disabledForegroundColor: accent.color.withValues(alpha: 0.38),
        padding: spacing.symmetric(
          horizontal: spacing.xl,
          vertical: spacing.md,
        ),
        shape: RoundedRectangleBorder(borderRadius: radius.mediumBorder),
        side: BorderSide(color: borderColor),
        textStyle: TextStyle(
          fontFamily: FontFamily.primary.name,
          fontWeight: FontWeights.semiBold.weight,
          fontSize: 14,
        ),
      ),
    );
  }

  static TextButtonThemeData _textButtonTheme({
    required AppAccent accent,
    required AppRadius radius,
    required AppSpacing spacing,
  }) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent.color,
        disabledForegroundColor: accent.color.withValues(alpha: 0.38),
        padding: spacing.symmetric(
          horizontal: spacing.lg,
          vertical: spacing.sm,
        ),
        shape: RoundedRectangleBorder(borderRadius: radius.smallBorder),
        textStyle: TextStyle(
          fontFamily: FontFamily.primary.name,
          fontWeight: FontWeights.medium.weight,
          fontSize: 14,
        ),
      ),
    );
  }

  static NavigationBarThemeData _navigationBarTheme({
    required Color background,
    required Color indicator,
    required Color selected,
    required Color unselected,
    required AppElevation elevation,
  }) {
    return NavigationBarThemeData(
      backgroundColor: background,
      elevation: elevation.level2,
      indicatorColor: indicator,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: FontFamily.primary.name,
          fontSize: 12,
          fontWeight: isSelected
              ? FontWeights.semiBold.weight
              : FontWeights.regular.weight,
          color: isSelected ? selected : unselected,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: isSelected ? selected : unselected,
          size: 24,
        );
      }),
    );
  }

  static BottomSheetThemeData _bottomSheetTheme({
    required Color background,
    required AppRadius radius,
    required AppElevation elevation,
  }) {
    return BottomSheetThemeData(
      backgroundColor: background,
      elevation: elevation.bottomSheet,
      modalElevation: elevation.bottomSheet,
      shape: RoundedRectangleBorder(borderRadius: radius.bottomSheetBorder),
      clipBehavior: Clip.antiAlias,
      showDragHandle: true,
    );
  }

  static DialogThemeData _dialogTheme({
    required Color background,
    required AppRadius radius,
    required AppElevation elevation,
    required Color textPrimary,
  }) {
    return DialogThemeData(
      backgroundColor: background,
      elevation: elevation.dialog,
      shape: RoundedRectangleBorder(borderRadius: radius.dialogBorder),
      titleTextStyle: TextStyle(
        fontFamily: FontFamily.primary.name,
        fontSize: 20,
        fontWeight: FontWeights.semiBold.weight,
        color: textPrimary,
      ),
      contentTextStyle: TextStyle(
        fontFamily: FontFamily.primary.name,
        fontSize: 14,
        fontWeight: FontWeights.regular.weight,
        color: textPrimary,
      ),
    );
  }

  static ChipThemeData _chipTheme({
    required Color background,
    required Color selected,
    required Color border,
    required Color label,
    required AppRadius radius,
    required AppSpacing spacing,
  }) {
    return ChipThemeData(
      backgroundColor: background,
      selectedColor: selected,
      disabledColor: background.withValues(alpha: 0.5),
      labelStyle: TextStyle(
        fontFamily: FontFamily.primary.name,
        fontSize: 12,
        fontWeight: FontWeights.medium.weight,
        color: label,
      ),
      padding: spacing.symmetric(horizontal: spacing.sm, vertical: spacing.xxs),
      shape: RoundedRectangleBorder(
        borderRadius: radius.pillBorder,
        side: BorderSide(color: border),
      ),
    );
  }

  static SwitchThemeData _switchTheme({
    required AppAccent accent,
    required Color trackOff,
    required Color borderOff,
  }) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.all(BrandColors.white),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return accent.color;
        return trackOff;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return accent.color;
        return borderOff;
      }),
      trackOutlineWidth: WidgetStateProperty.all(1),
      overlayColor: WidgetStateProperty.all(
        accent.color.withValues(alpha: 0.12),
      ),
    );
  }

  static CheckboxThemeData _checkboxTheme({
    required AppAccent accent,
    required Color border,
    required AppRadius radius,
  }) {
    return CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return accent.color;
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(BrandColors.white),
      side: BorderSide(color: border, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: radius.smallBorder),
    );
  }

  static RadioThemeData _radioTheme({required AppAccent accent}) {
    return RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return accent.color;
        return null;
      }),
    );
  }

  static SliderThemeData _sliderTheme({
    required AppAccent accent,
    required Color inactive,
  }) {
    return SliderThemeData(
      activeTrackColor: accent.color,
      inactiveTrackColor: inactive,
      thumbColor: accent.color,
      overlayColor: accent.color.withValues(alpha: 0.12),
    );
  }

  static SnackBarThemeData _snackBarTheme({
    required Color background,
    required Color content,
    required Color action,
    required AppRadius radius,
    required AppSpacing spacing,
  }) {
    return SnackBarThemeData(
      backgroundColor: background,
      contentTextStyle: TextStyle(
        fontFamily: FontFamily.primary.name,
        color: content,
        fontSize: 14,
      ),
      actionTextColor: action,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radius.mediumBorder),
      insetPadding: spacing.symmetric(
        horizontal: spacing.lg,
        vertical: spacing.sm,
      ),
    );
  }

  static TooltipThemeData _tooltipTheme({
    required Color background,
    required Color foreground,
    required AppRadius radius,
    required AppSpacing spacing,
  }) {
    return TooltipThemeData(
      decoration: BoxDecoration(
        color: background,
        borderRadius: radius.smallBorder,
      ),
      textStyle: TextStyle(
        fontFamily: FontFamily.primary.name,
        color: foreground,
        fontSize: 12,
      ),
      padding: spacing.symmetric(horizontal: spacing.sm, vertical: spacing.xs),
      waitDuration: const Duration(milliseconds: 500),
    );
  }
}
