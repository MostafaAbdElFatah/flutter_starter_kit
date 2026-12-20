// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../tokens/app_font_sizes.dart';
import '../tokens/app_font_weights.dart';
import '../tokens/app_opacity.dart';
import '../tokens/app_radius.dart';
import '../typography/app_text_styles.dart';
import 'app_colors.dart';

/// ============================================================================
///                              AppControlThemes
/// ============================================================================
///
/// Builds the component themes for **interactive controls** — buttons, chips
/// and selection controls (checkbox, radio, switch, slider).
///
/// It owns no colors of its own: every value is derived from the injected
/// semantic [AppColors] and the shared token scales, so switching theme
/// re-tints all controls with zero duplication. Consumed exclusively by
/// `AppDesignTheme`.
class AppControlThemes {
  /// Semantic colors of the theme being built.
  final AppColors colors;

  /// Corner-radius scale.
  final AppRadius radius;

  /// Interaction-opacity scale.
  final AppOpacity opacity;

  /// Semantic type scale.
  final AppTextStyles styles;

  const AppControlThemes({
    required this.colors,
    required this.radius,
    required this.opacity,
    required this.styles,
  });

  // ================================
  //          Shared helpers
  // ================================

  /// Minimum tap target for buttons.
  ///
  /// Uses a finite minimum width (`64`) so buttons lay out safely inside
  /// unconstrained horizontal parents (`Row`, `AlertDialog.actions`, `Wrap`).
  /// Wrap full-width buttons in `SizedBox(width: double.infinity)` or a
  /// `CrossAxisAlignment.stretch` column.
  Size get _buttonMinSize => const Size(64, 48);

  /// Button label style (16 / semi-bold), color contributed per button.
  TextStyle get _buttonLabel =>
      styles.button.copyWith(fontSize: AppFontSizes.lg);

  /// Chip/label style (14 / medium), color contributed per control.
  TextStyle get _label =>
      styles.bodySmall.copyWith(fontWeight: AppFontWeights.medium);

  /// Rounded shape shared by buttons and inputs.
  RoundedRectangleBorder get _buttonShape =>
      RoundedRectangleBorder(borderRadius: radius.smallRadius);

  // ================================
  //          Buttons
  // ================================

  /// High-emphasis filled button (accent background, on-accent label).
  ElevatedButtonThemeData get elevatedButton => ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.primary.withValues(alpha: opacity.disabled);
        }
        return colors.primary;
      }),
      foregroundColor: WidgetStateProperty.all(colors.onPrimary),
      overlayColor: WidgetStateProperty.all(
        colors.onPrimary.withValues(alpha: opacity.pressed),
      ),
      elevation: WidgetStateProperty.all(0),
      minimumSize: WidgetStateProperty.all(_buttonMinSize),
      shape: WidgetStateProperty.all(_buttonShape),
      textStyle: WidgetStateProperty.all(_buttonLabel),
    ),
  );

  /// M3 filled button, matched to [elevatedButton] for visual parity.
  FilledButtonThemeData get filledButton => FilledButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.primary.withValues(alpha: opacity.disabled);
        }
        return colors.primary;
      }),
      foregroundColor: WidgetStateProperty.all(colors.onPrimary),
      minimumSize: WidgetStateProperty.all(_buttonMinSize),
      shape: WidgetStateProperty.all(_buttonShape),
      textStyle: WidgetStateProperty.all(_buttonLabel),
    ),
  );

  /// Medium-emphasis outlined button (accent outline + label).
  OutlinedButtonThemeData get outlinedButton => OutlinedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.all(Colors.transparent),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.primary.withValues(alpha: opacity.disabled);
        }
        return colors.primary;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        final disabled = states.contains(WidgetState.disabled);
        return BorderSide(
          color: disabled ? colors.border : colors.primary,
          width: 1.5,
        );
      }),
      elevation: WidgetStateProperty.all(0),
      minimumSize: WidgetStateProperty.all(_buttonMinSize),
      shape: WidgetStateProperty.all(_buttonShape),
      textStyle: WidgetStateProperty.all(_buttonLabel),
    ),
  );

  /// Low-emphasis text button (accent label, no container).
  TextButtonThemeData get textButton => TextButtonThemeData(
    style: ButtonStyle(
      foregroundColor: WidgetStateProperty.all(colors.primary),
      overlayColor: WidgetStateProperty.all(
        colors.primary.withValues(alpha: opacity.hover),
      ),
      textStyle: WidgetStateProperty.all(_buttonLabel),
      shape: WidgetStateProperty.all(_buttonShape),
    ),
  );

  // ================================
  //          Chips
  // ================================

  /// Pill-shaped chips using surface container fills and accent selection.
  ChipThemeData get chip => ChipThemeData(
    backgroundColor: colors.surfaceContainer,
    selectedColor: colors.primary.withValues(alpha: opacity.pressed),
    disabledColor: colors.disabled,
    labelStyle: _label.copyWith(color: colors.textPrimary),
    secondaryLabelStyle: _label.copyWith(color: colors.primary),
    side: BorderSide(color: colors.border),
    shape: RoundedRectangleBorder(borderRadius: radius.pillRadius),
  );

  // ================================
  //          Selection controls
  // ================================

  /// Checkbox — accent fill when selected, strong border otherwise.
  CheckboxThemeData get checkbox => CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      return states.contains(WidgetState.selected)
          ? colors.primary
          : Colors.transparent;
    }),
    checkColor: WidgetStateProperty.all(colors.onPrimary),
    side: BorderSide(color: colors.borderStrong, width: 1.5),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
  );

  /// Radio — accent when selected, strong border otherwise.
  RadioThemeData get radio => RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      return states.contains(WidgetState.selected)
          ? colors.primary
          : colors.borderStrong;
    }),
  );

  /// Switch — white thumb, accent track when on, border track when off.
  SwitchThemeData get switchTheme => SwitchThemeData(
    trackOutlineWidth: WidgetStateProperty.all(0),
    trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    thumbColor: WidgetStateProperty.all(colors.onPrimary),
    overlayColor: WidgetStateProperty.all(
      colors.primary.withValues(alpha: opacity.hover),
    ),
    trackColor: WidgetStateProperty.resolveWith((states) {
      return states.contains(WidgetState.selected)
          ? colors.primary
          : colors.border;
    }),
  );

  /// Slider — accent active track/thumb over a muted inactive track.
  SliderThemeData get slider => SliderThemeData(
    activeTrackColor: colors.primary,
    inactiveTrackColor: colors.surfaceVariant,
    thumbColor: colors.primary,
    overlayColor: colors.primary.withValues(alpha: opacity.hover),
  );
}
