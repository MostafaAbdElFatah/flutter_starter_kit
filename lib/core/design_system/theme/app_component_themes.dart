// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../tokens/app_elevation.dart';
import '../tokens/app_radius.dart';
import '../typography/app_text_styles.dart';
import 'app_colors.dart';

/// ============================================================================
///                             AppComponentThemes
/// ============================================================================
///
/// Builds the component themes for **surfaces and structure** — app bar,
/// navigation bar, sheets, dialogs, cards, inputs, indicators, overlays and
/// text selection.
///
/// Every value flows from the injected semantic [AppColors] and the token
/// scales, so no color or shape is hardcoded and theme switches propagate
/// everywhere. Consumed exclusively by `AppDesignTheme`.
class AppComponentThemes {
  /// Semantic colors of the theme being built.
  final AppColors colors;

  /// Corner-radius scale.
  final AppRadius radius;

  /// Elevation scale.
  final AppElevation elevation;

  /// Semantic type scale.
  final AppTextStyles styles;

  const AppComponentThemes({
    required this.colors,
    required this.radius,
    required this.elevation,
    required this.styles,
  });

  // ================================
  //          Top-level surfaces
  // ================================

  /// Flat app bar tinted to the navigation surface.
  AppBarTheme get appBar => AppBarTheme(
    backgroundColor: colors.surface,
    foregroundColor: colors.textPrimary,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    titleTextStyle: styles.sectionTitle.copyWith(color: colors.textPrimary),
    iconTheme: IconThemeData(color: colors.textPrimary),
  );

  /// Bottom navigation bar with an accent-tinted selection indicator.
  NavigationBarThemeData get navigationBar => NavigationBarThemeData(
    backgroundColor: colors.surface,
    indicatorColor: colors.primary.withValues(alpha: 0.12),
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    labelTextStyle: WidgetStateProperty.resolveWith((states) {
      final selected = states.contains(WidgetState.selected);
      return styles.caption.copyWith(
        color: selected ? colors.primary : colors.textSecondary,
      );
    }),
    iconTheme: WidgetStateProperty.resolveWith((states) {
      final selected = states.contains(WidgetState.selected);
      return IconThemeData(
        color: selected ? colors.primary : colors.textSecondary,
      );
    }),
  );

  /// Rounded, tint-free bottom sheet.
  BottomSheetThemeData get bottomSheet => BottomSheetThemeData(
    backgroundColor: colors.surface,
    modalBackgroundColor: colors.surface,
    surfaceTintColor: Colors.transparent,
    elevation: elevation.dialog,
    modalElevation: elevation.dialog,
    shape: RoundedRectangleBorder(borderRadius: radius.bottomSheetRadius),
  );

  /// Dialog surface with typed title/content styles.
  DialogThemeData get dialog => DialogThemeData(
    backgroundColor: colors.surface,
    surfaceTintColor: Colors.transparent,
    elevation: elevation.dialog,
    shape: RoundedRectangleBorder(borderRadius: radius.dialogRadius),
    titleTextStyle: styles.sectionTitle.copyWith(color: colors.textPrimary),
    contentTextStyle: styles.body.copyWith(color: colors.textSecondary),
  );

  /// Card with a hairline border and no surface tint.
  CardThemeData get card => CardThemeData(
    color: colors.surface,
    surfaceTintColor: Colors.transparent,
    elevation: elevation.card,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: radius.cardRadius,
      side: BorderSide(color: colors.border),
    ),
  );

  /// Popup menu surface.
  PopupMenuThemeData get popupMenu => PopupMenuThemeData(
    color: colors.surface,
    surfaceTintColor: Colors.transparent,
    elevation: elevation.level2,
    shape: RoundedRectangleBorder(borderRadius: radius.mediumRadius),
    textStyle: styles.body.copyWith(color: colors.textPrimary),
  );

  // ================================
  //          Inputs & indicators
  // ================================

  /// Filled input decoration with radius-consistent borders.
  InputDecorationTheme get input => InputDecorationTheme(
    filled: true,
    fillColor: colors.surfaceContainer,
    hintStyle: styles.body.copyWith(color: colors.textDisabled),
    labelStyle: styles.bodySmall.copyWith(color: colors.textSecondary),
    border: _inputBorder(colors.border),
    enabledBorder: _inputBorder(colors.border),
    focusedBorder: _inputBorder(colors.primary, width: 1.5),
    errorBorder: _inputBorder(colors.error),
    focusedErrorBorder: _inputBorder(colors.error, width: 1.5),
  );

  /// One radius-consistent [OutlineInputBorder] in the given [color].
  OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: radius.smallRadius,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  /// Divider hairline.
  DividerThemeData get divider =>
      DividerThemeData(color: colors.divider, thickness: 1, space: 1);

  /// Accent progress indicators over a muted track.
  ProgressIndicatorThemeData get progressIndicator =>
      ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceVariant,
        circularTrackColor: colors.surfaceVariant,
        refreshBackgroundColor: colors.surface,
      );

  /// Default icon color.
  IconThemeData get icon => IconThemeData(color: colors.textPrimary, size: 24);

  // ================================
  //          Overlays & selection
  // ================================

  /// Tooltip using the inverse (ink) surface for contrast.
  TooltipThemeData get tooltip => TooltipThemeData(
    decoration: BoxDecoration(
      color: colors.textPrimary,
      borderRadius: radius.smallRadius,
    ),
    textStyle: styles.caption.copyWith(color: colors.surface),
  );

  /// Floating snackbar on the inverse surface with an accent action.
  SnackBarThemeData get snackBar => SnackBarThemeData(
    backgroundColor: colors.textPrimary,
    contentTextStyle: styles.body.copyWith(color: colors.surface),
    actionTextColor: colors.primary,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: radius.smallRadius),
  );

  /// Accent cursor, selection wash and handles.
  TextSelectionThemeData get textSelection => TextSelectionThemeData(
    cursorColor: colors.primary,
    selectionColor: colors.primary.withValues(alpha: 0.24),
    selectionHandleColor: colors.primary,
  );

  /// Scrollbar thumb using the strong border color.
  ScrollbarThemeData get scrollbar => ScrollbarThemeData(
    thumbColor: WidgetStateProperty.all(colors.borderStrong),
    radius: Radius.circular(radius.small),
  );

  /// Floating action button on the accent color.
  FloatingActionButtonThemeData get fab => FloatingActionButtonThemeData(
    backgroundColor: colors.primary,
    foregroundColor: colors.onPrimary,
    elevation: elevation.fab,
    shape: RoundedRectangleBorder(borderRadius: radius.largeRadius),
  );
}
