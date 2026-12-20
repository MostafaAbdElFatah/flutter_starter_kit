/// ============================================================================
///                               AppIconSizes
/// ============================================================================
///
/// Layer 0 — Raw icon-size tokens.
///
/// Unlike spacing, icon sizes in the app do not follow a geometric scale —
/// they are tuned per icon against text baselines and touch targets, often
/// through the responsive `.w` unit. Renaming them into a fuzzy scale (small/
/// medium/large) would force visible snapping, so these tokens are
/// **value-named**: `i20` is 20 logical pixels, always.
///
/// The win is centralisation: every icon dimension lives here, so a global
/// icon audit or rescale is one file away. Combine with responsive units at
/// the call site: `size: AppIconSizes.i22.w`.
abstract final class AppIconSizes {
  const AppIconSizes._();

  static const double i14 = 14;
  static const double i16 = 16;
  static const double i18 = 18;
  static const double i19 = 19;
  static const double i20 = 20;
  static const double i22 = 22;
  static const double i24 = 24;
  static const double i26 = 26;
  static const double i28 = 28;
  static const double i30 = 30;
  static const double i32 = 32;
  static const double i40 = 40;
  static const double i44 = 44;

  /// Hero / empty-state illustration icons.
  static const double i60 = 60;
  static const double i64 = 64;
  static const double i66 = 66;
  static const double i68 = 68;
  static const double i70 = 70;
}
