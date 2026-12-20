import 'package:flutter/widgets.dart';

/// ============================================================================
///                              AppFontWeights
/// ============================================================================
///
/// Layer 0 — Raw typography weight tokens.
///
/// The constrained set of weights the design system may use, plus the app's
/// font families. Restricting weights to this list keeps the shipped font
/// assets small (only these weights need `.ttf` files in `pubspec.yaml`) and
/// keeps the UI visually consistent.
///
/// UI code should never import this file directly — weights are baked into
/// `AppTextStyles` and tweaked at call sites via `copyWith` only when a
/// semantic style explicitly allows it.
abstract final class AppFontWeights {
  const AppFontWeights._();

  /// `w400` — default reading weight.
  static const FontWeight regular = FontWeight.w400;

  /// `w500` — mild emphasis (labels, buttons).
  static const FontWeight medium = FontWeight.w500;

  /// `w600` — titles and headings.
  static const FontWeight semiBold = FontWeight.w600;

  /// `w700` — page-level headings and strong emphasis.
  static const FontWeight bold = FontWeight.w700;

  /// `w800` — display-level emphasis.
  static const FontWeight extraBold = FontWeight.w800;

  /// `w900` — heaviest display weight.
  static const FontWeight heavy = FontWeight.w900;
}

/// The font families bundled with the app (see `pubspec.yaml` fonts section).
abstract final class AppFontFamilies {
  const AppFontFamilies._();

  /// Primary UI family.
  static const String primary = 'SuisseIntl';

  /// Secondary family — Cairo (Arabic script support).
  static const String secondary = 'Cairo';
}
