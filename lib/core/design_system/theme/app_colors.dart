// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../tokens/app_color_tokens.dart';

/// ============================================================================
///                                 AppColors
/// ============================================================================
///
/// Layer 1 — Semantic colors, delivered as a [ThemeExtension].
///
/// Each field names a **role** (`textSecondary`, `error`, `surface`), never a
/// hue. The Light and Dark themes each register their own instance, so any
/// widget that reads `context.colors.textSecondary` is automatically correct in
/// both modes — no `isDarkMode` branching in UI code, ever.
///
/// Roles that Material already models (primary, error, surface…) are *also*
/// mirrored into the [ColorScheme] by the theme builder so stock Material
/// widgets pick them up; this extension exists for the roles Material has no
/// slot for (`textSecondary`, `success`, `link`, …) and to give all colors one
/// uniform access path: `context.colors.*`.
///
/// Example usage:
/// ```dart
/// Text('Subtitle', style: context.bodySmall
///     .copyWith(color: context.colors.textSecondary));
/// ```
@immutable
class AppColors extends ThemeExtension<AppColors> {
  // --- Brand roles -----------------------------------------------------------

  /// The accent: primary actions, active states, selection.
  final Color primary;

  /// Ink rendered on top of [primary] fills.
  final Color onPrimary;

  /// Complementary accent (brand gold).
  final Color secondary;

  // --- Surfaces --------------------------------------------------------------

  /// Scaffold / page background.
  final Color background;

  /// Cards, sheets, dialogs, navigation surfaces.
  final Color surface;

  /// Slightly recessed fill on top of [surface] (inputs, chips).
  final Color surfaceContainer;

  /// Stronger contained fill (progress tracks, placeholders).
  final Color surfaceVariant;

  // --- Strokes ---------------------------------------------------------------

  /// Default hairline border around cards and inputs.
  final Color border;

  /// Emphasised border (unselected controls, scrollbar thumb).
  final Color borderStrong;

  /// Divider hairline between list items.
  final Color divider;

  // --- Ink -------------------------------------------------------------------

  /// Default text color.
  final Color textPrimary;

  /// De-emphasised text (subtitles, metadata).
  final Color textSecondary;

  /// Disabled / placeholder text.
  final Color textDisabled;

  /// Ink over imagery, video and glass surfaces — fixed white in both themes
  /// because the backdrop is media, not a themed surface.
  final Color textOnMedia;

  // --- States ----------------------------------------------------------------

  /// Translucent wash for hover / pressed feedback on surfaces.
  final Color overlay;

  /// Translucent fill for disabled controls.
  final Color disabled;

  /// Soft drop-shadow color for elevated custom containers.
  final Color shadow;

  // --- Feedback --------------------------------------------------------------

  final Color error;
  final Color success;
  final Color warning;
  final Color link;

  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.surfaceContainer,
    required this.surfaceVariant,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.textOnMedia,
    required this.overlay,
    required this.disabled,
    required this.shadow,
    required this.error,
    required this.success,
    required this.warning,
    required this.link,
  });

  /// Semantic mapping for the Light theme.
  static const AppColors light = AppColors(
    primary: AppColorTokens.green500,
    onPrimary: AppColorTokens.white,
    secondary: AppColorTokens.gold500,
    background: AppColorTokens.grey100,
    surface: AppColorTokens.white,
    surfaceContainer: AppColorTokens.grey50,
    surfaceVariant: AppColorTokens.grey200,
    border: AppColorTokens.grey350,
    borderStrong: AppColorTokens.grey400,
    divider: AppColorTokens.grey300,
    textPrimary: AppColorTokens.grey900,
    textSecondary: AppColorTokens.grey550,
    textDisabled: AppColorTokens.grey400,
    textOnMedia: AppColorTokens.white,
    overlay: AppColorTokens.black08,
    disabled: AppColorTokens.black12,
    shadow: AppColorTokens.black16,
    error: AppColorTokens.red600,
    success: AppColorTokens.green600,
    warning: AppColorTokens.amber600,
    link: AppColorTokens.blue600,
  );

  /// Semantic mapping for the Dark theme.
  ///
  /// Same primitives, different assignments — surfaces darken, ink lightens,
  /// washes flip from black to white.
  static const AppColors dark = AppColors(
    primary: AppColorTokens.green500,
    onPrimary: AppColorTokens.white,
    secondary: AppColorTokens.gold500,
    background: AppColorTokens.grey950,
    surface: AppColorTokens.grey925,
    surfaceContainer: AppColorTokens.grey900,
    surfaceVariant: AppColorTokens.grey850,
    border: AppColorTokens.grey700,
    borderStrong: AppColorTokens.grey600,
    divider: AppColorTokens.grey850,
    textPrimary: AppColorTokens.white,
    textSecondary: AppColorTokens.grey400,
    textDisabled: AppColorTokens.grey550,
    textOnMedia: AppColorTokens.white,
    overlay: AppColorTokens.white08,
    disabled: AppColorTokens.white12,
    shadow: AppColorTokens.white16,
    error: AppColorTokens.red600,
    success: AppColorTokens.green600,
    warning: AppColorTokens.amber600,
    link: AppColorTokens.blue600,
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? surfaceContainer,
    Color? surfaceVariant,
    Color? border,
    Color? borderStrong,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? textOnMedia,
    Color? overlay,
    Color? disabled,
    Color? shadow,
    Color? error,
    Color? success,
    Color? warning,
    Color? link,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      textOnMedia: textOnMedia ?? this.textOnMedia,
      overlay: overlay ?? this.overlay,
      disabled: disabled ?? this.disabled,
      shadow: shadow ?? this.shadow,
      error: error ?? this.error,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      link: link ?? this.link,
    );
  }

  /// Smoothly interpolates every role so theme-mode changes animate instead of
  /// snapping (Flutter calls this during `ThemeData` transitions).
  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainer: Color.lerp(
        surfaceContainer,
        other.surfaceContainer,
        t,
      )!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      textOnMedia: Color.lerp(textOnMedia, other.textOnMedia, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      link: Color.lerp(link, other.link, t)!,
    );
  }
}
