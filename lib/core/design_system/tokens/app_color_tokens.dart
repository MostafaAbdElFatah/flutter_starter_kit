import 'package:flutter/widgets.dart';

/// ============================================================================
///                              AppColorTokens
/// ============================================================================
///
/// Layer 0 — Raw color primitives (the palette).
///
/// Every hex value used by the design system is declared exactly once, here.
/// These names describe **what the color is** (hue + step), never **what it is
/// for** — purpose is assigned one layer up, in the semantic `AppColors`
/// ThemeExtension, which maps these primitives onto roles per brightness.
///
/// Prefer `context.colors.*` in UI code so colors stay theme-aware; reach for
/// a raw token only when a color is genuinely fixed across themes (e.g. ink on
/// top of a brand fill).
abstract final class AppColorTokens {
  const AppColorTokens._();

  // ==========================================================================
  //          Absolutes
  // ==========================================================================

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  // ==========================================================================
  //          Neutrals (light → dark)
  // ==========================================================================

  /// `#F8F8F8` — faintest fill on white.
  static const Color grey50 = Color(0xFFF8F8F8);

  /// `#F7F7F7` — light app background.
  static const Color grey100 = Color(0xFFF7F7F7);

  /// `#F0F7F7` — cool near-white tint.
  static const Color grey150 = Color(0xFFF0F7F7);

  /// `#EFF1F5` — cool light fill.
  static const Color grey200 = Color(0xFFEFF1F5);

  /// `#EAEBF4` — bright cool grey.
  static const Color grey250 = Color(0xFFEAEBF4);

  /// `#E9E9E9` — hairline dividers.
  static const Color grey300 = Color(0xFFE9E9E9);

  /// `#E3E3E3` — light borders.
  static const Color grey350 = Color(0xFFE3E3E3);

  /// `#BCBCBC` — strong borders, muted ink.
  static const Color grey400 = Color(0xFFBCBCBC);

  /// `#A09CAB` — lavender-leaning mid grey.
  static const Color grey500 = Color(0xFFA09CAB);

  /// `#8F8F8F` — secondary ink on light surfaces.
  static const Color grey550 = Color(0xFF8F8F8F);

  /// `#808080` — true mid grey.
  static const Color grey600 = Color(0xFF808080);

  /// `#797979` — mid grey, warm step.
  static const Color grey650 = Color(0xFF797979);

  /// `#495252` — desaturated slate.
  static const Color grey700 = Color(0xFF495252);

  /// `#231F20` — dark elevated surface.
  static const Color grey850 = Color(0xFF231F20);

  /// `#1C1C1C` — near-black ink / dark surface.
  static const Color grey900 = Color(0xFF1C1C1C);

  /// `#1C1B1F` — dark surface, violet-leaning.
  static const Color grey925 = Color(0xFF1C1B1F);

  /// `#111214` — darkest app background.
  static const Color grey950 = Color(0xFF111214);

  // ==========================================================================
  //          Translucent washes (overlays, states)
  // ==========================================================================

  static const Color black04 = Color(0x0A000000);
  static const Color black08 = Color(0x14000000);
  static const Color black12 = Color(0x1F000000);
  static const Color black16 = Color(0x29000000);
  static const Color black24 = Color(0x3D000000);
  static const Color black38 = Color(0x61000000);
  static const Color black54 = Color(0x8A000000);

  static const Color white04 = Color(0x0AFFFFFF);
  static const Color white08 = Color(0x14FFFFFF);
  static const Color white12 = Color(0x1FFFFFFF);
  static const Color white16 = Color(0x29FFFFFF);
  static const Color white24 = Color(0x3DFFFFFF);
  static const Color white38 = Color(0x61FFFFFF);
  static const Color white54 = Color(0x8AFFFFFF);

  // ==========================================================================
  //          Greens (brand identity)
  // ==========================================================================

  /// `#00C466` — vivid, high-energy green.
  static const Color green400 = Color(0xFF00C466);

  /// `#35C26C` — the primary brand green.
  static const Color green500 = Color(0xFF35C26C);

  /// `#009F50` — stronger, saturated green (success-leaning).
  static const Color green600 = Color(0xFF009F50);

  /// `#2E8B57` — classic sea green.
  static const Color green700 = Color(0xFF2E8B57);

  /// `#004E33` — deep forest green.
  static const Color green800 = Color(0xFF004E33);

  /// `#2E3D3C` — very dark desaturated green, near-ink.
  static const Color green900 = Color(0xFF2E3D3C);

  /// `#007577` — deep brand teal.
  static const Color teal600 = Color(0xFF007577);

  // ==========================================================================
  //          Warm hues
  // ==========================================================================

  /// `#FFA133` — brand gold, the secondary accent.
  static const Color gold500 = Color(0xFFFFA133);

  /// `#B68B58` — warm wood tone (illustrations).
  static const Color brown400 = Color(0xFFB68B58);

  /// `#9C7645` — warm brand brown.
  static const Color brown500 = Color(0xFF9C7645);

  /// `#BEBF7D` — muted olive.
  static const Color olive400 = Color(0xFFBEBF7D);

  // ==========================================================================
  //          Indigos
  // ==========================================================================

  /// `#4B4E85` — brand indigo.
  static const Color indigo600 = Color(0xFF4B4E85);

  /// `#8385B2` — lighter indigo companion.
  static const Color indigo400 = Color(0xFF8385B2);

  // ==========================================================================
  //          Feedback hues
  // ==========================================================================

  /// `#E47B74` — soft error tint.
  static const Color red300 = Color(0xFFE47B74);

  /// `#E52222` — alternate error red.
  static const Color red500 = Color(0xFFE52222);

  /// `#EE0000` — the error red.
  static const Color red600 = Color(0xFFEE0000);

  /// `#C61D23` — strong error red.
  static const Color red700 = Color(0xFFC61D23);

  /// `#F57C00` — warning amber.
  static const Color amber600 = Color(0xFFF57C00);

  /// `#1877F2` — info / link blue.
  static const Color blue600 = Color(0xFF1877F2);

  /// `#1565C0` — deep action blue (illustration accents).
  static const Color blue700 = Color(0xFF1565C0);

  /// `#00A2A5` — bright teal (illustration accents).
  static const Color teal500 = Color(0xFF00A2A5);
}
