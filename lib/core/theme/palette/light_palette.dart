import 'package:flutter/material.dart';

import 'brand_colors.dart';

/// Every color consumed by the light theme.
///
/// Contains only raw [Color] constants — no [ThemeData] or [ThemeExtension].
abstract final class LightPalette {
  LightPalette._();

  // ── Surfaces ────────────────────────────────────────────────────────────

  static const background = BrandColors.white;
  static const surface = Color(0xFFF8F8F8);
  static const surfaceContainer = Color(0xFFF0F7F7);
  static const surfaceContainerHigh = Color(0xFFEFF1F5);
  static const surfaceContainerHighest = Color(0xFFE9E9E9);
  static const surfaceMuted = Color(0xFFE3E3E3);

  // ── Borders & dividers ──────────────────────────────────────────────────

  static const border = Color(0xFFE3E3E3);
  static const borderStrong = Color(0xFFBCBCBC);
  static const divider = Color(0xFFBCBCBC);
  static const outline = Color(0xFFBCBCBC);
  static const outlineVariant = Color(0xFFE3E3E3);

  // ── Text ────────────────────────────────────────────────────────────────

  static const textPrimary = Color(0xFF1C1B1F);
  static const textSecondary = Color(0xFF495252);
  static const textTertiary = Color(0xFF797979);
  static const textDisabled = Color(0xFFA09CAB);
  static const textOnAccent = BrandColors.white;

  // ── Semantic ────────────────────────────────────────────────────────────

  static const success = BrandColors.successGreen;
  static const warning = BrandColors.warningOrange;
  static const error = BrandColors.errorRed;
  static const info = BrandColors.infoBlue;

  // ── Inverse ─────────────────────────────────────────────────────────────

  static const inverseSurface = Color(0xFF1C1B1F);
  static const onInverseSurface = BrandColors.white;

  // ── Overlay ─────────────────────────────────────────────────────────────

  static const scrim = Color(0x99000000);
  static const shadow = Color(0x1A000000);
}
