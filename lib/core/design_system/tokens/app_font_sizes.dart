/// ============================================================================
///                               AppFontSizes
/// ============================================================================
///
/// Layer 0 — Raw typography size tokens.
///
/// A single, constrained scale of font sizes. Nothing in the app is allowed to
/// invent a font size: every [TextStyle] in the design system references one of
/// these constants, so changing the global scale means editing this one file.
///
/// The names are *sizes*, not *meanings* — semantic meaning is assigned one
/// layer up, in `AppTextStyles`. UI code should never import this file
/// directly.
abstract final class AppFontSizes {
  const AppFontSizes._();

  /// `10` — smallest legible size (overlines, badges).
  static const double xs = 10;

  /// `12` — captions and helper text.
  static const double sm = 12;

  /// `14` — secondary body text and buttons.
  static const double md = 14;

  /// `16` — default body text.
  static const double lg = 16;

  /// `18` — card titles and emphasized rows.
  static const double xl = 18;

  /// `20` — section titles.
  static const double xxl = 20;

  /// `24` — page titles.
  static const double xxxl = 24;

  /// `32` — hero / display headings.
  static const double display = 32;
}
