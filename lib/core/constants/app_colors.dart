import 'package:flutter/material.dart';

import '../theme/palette/brand_colors.dart';
import '../theme/palette/light_palette.dart';

/// Legacy static color tokens kept for existing shared widgets.
///
/// New UI should prefer [ColorScheme] and the theme extensions exposed from
/// `core/theme`, but these aliases preserve compatibility while components are
/// migrated gradually.
abstract final class AppColors {
  AppColors._();

  static const Color primary = BrandColors.accentGreen;
  static const Color secondary = BrandColors.brandGold;
  static const Color red = BrandColors.errorRed;

  static const Color white = BrandColors.white;
  static const Color black = BrandColors.black;

  static const Color backgroundColor = LightPalette.background;
  static const Color silver = LightPalette.borderStrong;
  static const Color surfieGreen = BrandColors.accentGreen;

  static const Color blackRussian = Color(0xFF1C1B1F);
  static const Color spunPearl = Color(0xFFA09CAB);
  static const Color whiteSmoke = Color(0xFFF5F5F5);
  static const Color solitude = Color(0xFFEFF1F5);
  static const Color fireEngineRed = BrandColors.errorRed;
  static const Color purpleNavy = Color(0xFF4E4B7A);
  static const Color pastelIndigo = Color(0xFF8685D8);
  static const Color blueWhite = Color(0xFFEAF4FF);
  static const Color chablis = Color(0xFFFFF4F4);
  static const Color chineseSilver = Color(0xFFCCCCCC);
  static const Color sweetGrey = Color(0xFFB6B6B6);
}
