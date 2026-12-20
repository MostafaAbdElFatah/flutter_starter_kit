// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../tokens/app_duration.dart';
import '../tokens/app_elevation.dart';
import '../tokens/app_opacity.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../typography/app_text_styles.dart';

/// ============================================================================
///                           DesignSystemContext
/// ============================================================================
///
/// Layer 3 — Ergonomic access. The only import UI code needs.
///
/// Widgets read the design system through these getters instead of
/// `Theme.of(context).extension<…>()!` chains. Every getter resolves against
/// the *active* theme, so the same widget code is correct in Light and Dark,
/// and falls back to the canonical defaults if a test pumps a widget without
/// the app theme — call sites never see null.
///
/// Example usage:
/// ```dart
/// Text('Stores near you', style: context.sectionTitle);
/// Text(error, style: context.errorText);
/// Container(color: context.colors.surface);
/// ```
extension DesignSystemContext on BuildContext {
  // ==========================================================================
  //          Material essentials
  // ==========================================================================

  /// The active [ThemeData].
  ThemeData get theme => Theme.of(this);

  /// The Material [ColorScheme] — prefer this for standard color slots.
  ColorScheme get colorScheme => theme.colorScheme;

  /// The Material [TextTheme].
  TextTheme get textTheme => theme.textTheme;

  /// Whether the app is currently in dark mode.
  bool get isDarkMode => theme.brightness == Brightness.dark;

  // ==========================================================================
  //          Roots
  // ==========================================================================

  /// The semantic color roles of the active theme.
  AppColors get colors => theme.extension<AppColors>() ?? AppColors.light;

  /// The semantic type scale of the active theme.
  AppTextStyles get textStyles =>
      theme.extension<AppTextStyles>() ?? AppTextStyles.standard;

  // ==========================================================================
  //          Token scales
  // ==========================================================================

  /// The spacing scale.
  AppSpacing get spacing =>
      theme.extension<AppSpacing>() ?? AppSpacing.standard;

  /// The corner-radius scale.
  AppRadius get radius => theme.extension<AppRadius>() ?? AppRadius.standard;

  /// The elevation scale.
  AppElevation get elevation =>
      theme.extension<AppElevation>() ?? AppElevation.standard;

  /// The interaction-opacity scale.
  AppOpacity get opacity =>
      theme.extension<AppOpacity>() ?? AppOpacity.standard;

  /// The motion-duration scale.
  AppDuration get durations =>
      theme.extension<AppDuration>() ?? AppDuration.standard;

  // ==========================================================================
  //          Typography shortcuts
  // ==========================================================================
  //
  // Roles whose color is always the same are pre-inked here (error, link,
  // caption); the rest inherit `textPrimary` from the DefaultTextStyle that
  // the theme's TextTheme establishes.

  TextStyle get pageTitle => textStyles.pageTitle;

  TextStyle get sectionTitle => textStyles.sectionTitle;

  TextStyle get cardTitle => textStyles.cardTitle;

  TextStyle get body => textStyles.body;

  TextStyle get bodySmall => textStyles.bodySmall;

  /// Caption pre-inked with the secondary text color — metadata is muted by
  /// definition. Use `textStyles.caption` if you need it un-inked.
  TextStyle get caption =>
      textStyles.caption.copyWith(color: colors.textSecondary);

  TextStyle get buttonText => textStyles.button;

  /// Error style pre-inked with the theme's error color.
  TextStyle get errorText => textStyles.errorText.copyWith(color: colors.error);

  /// Link style pre-inked with the theme's link color.
  TextStyle get link => textStyles.link.copyWith(
    color: colors.link,
    decorationColor: colors.link,
  );
}
