import 'package:flutter/material.dart';

import 'brand_colors.dart';

/// Every color consumed by the dark theme.
///
/// Contains only raw [Color] constants — no [ThemeData] or [ThemeExtension].
abstract final class DarkPalette {
  DarkPalette._();

  // ── Surfaces ────────────────────────────────────────────────────────────

  static const background = Color(0xFF121212);
  static const surface = Color(0xFF1C1B1F);
  static const surfaceContainer = Color(0xFF231F20);
  static const surfaceContainerHigh = Color(0xFF2A2A2A);
  static const surfaceContainerHighest = Color(0xFF333333);
  static const surfaceMuted = Color(0xFF3A3A3A);

  // ── Borders & dividers ──────────────────────────────────────────────────

  static const border = Color(0xFF3A3A3A);
  static const borderStrong = Color(0xFF555555);
  static const divider = Color(0xFF444444);
  static const outline = Color(0xFF555555);
  static const outlineVariant = Color(0xFF3A3A3A);

  // ── Text ────────────────────────────────────────────────────────────────

  static const textPrimary = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFFB0B0B0);
  static const textTertiary = Color(0xFF8F8F8F);
  static const textDisabled = Color(0xFF666666);
  static const textOnAccent = BrandColors.white;

  // ── Semantic ────────────────────────────────────────────────────────────

  static const success = BrandColors.successGreen;
  static const warning = BrandColors.warningOrange;
  static const error = BrandColors.errorRed;
  static const info = BrandColors.infoBlue;

  // ── Inverse ─────────────────────────────────────────────────────────────

  static const inverseSurface = Color(0xFFF5F5F5);
  static const onInverseSurface = Color(0xFF1C1B1F);

  // ── Overlay ─────────────────────────────────────────────────────────────

  static const scrim = Color(0xCC000000);
  static const shadow = Color(0x66000000);
}
