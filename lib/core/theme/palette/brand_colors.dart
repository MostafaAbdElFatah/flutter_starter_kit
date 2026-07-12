import 'package:flutter/material.dart';

/// Brand colors that remain constant across light and dark themes.
///
/// These values are the single source of truth for brand identity and
/// must never be duplicated in palette or extension files.
abstract final class BrandColors {
  BrandColors._();

  // ── Brand identity ──────────────────────────────────────────────────────

  static const brandGold = Color(0xFFC9A227);
  static const brandBrown = Color(0xFF6B4C3B);
  static const logoColor = Color(0xFF007577);
  static const splashColor = Color(0xFF007577);

  // ── Accent seeds ────────────────────────────────────────────────────────

  static const accentBrown = Color(0xFF6B4C3B);
  static const accentGreen = Color(0xFF007577);
  static const accentTerracotta = Color(0xFFC75B39);
  static const accentBlue = Color(0xFF1877F2);

  // ── Semantic status (theme-independent) ─────────────────────────────────

  static const successGreen = Color(0xFF009F50);
  static const warningOrange = Color(0xFFE67E22);
  static const errorRed = Color(0xFFEE0000);
  static const infoBlue = Color(0xFF1877F2);

  // ── Neutral anchors ─────────────────────────────────────────────────────

  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
}
