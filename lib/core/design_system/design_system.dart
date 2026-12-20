/// ============================================================================
///                               Design System
/// ============================================================================
///
/// Single entry point for the SaudiGuide design system.
///
/// Layering (each layer only depends on the one below it):
///   0. tokens/      — raw values: sizes, weights, hex colors. No meaning.
///   1. typography/ + theme/app_colors — semantic roles as ThemeExtensions.
///   2. theme/app_design_theme — assembles ThemeData for light & dark.
///   3. extensions/  — BuildContext sugar; the only API widgets use.
///
/// UI code should import this barrel and speak in roles:
/// `context.pageTitle`, `context.colors.error` — never raw tokens.
library;

export 'extensions/design_system_context.dart';
export 'theme/app_colors.dart';
export 'theme/app_component_themes.dart';
export 'theme/app_control_themes.dart';
export 'theme/app_design_theme.dart';
export 'tokens/app_color_tokens.dart';
export 'tokens/app_duration.dart';
export 'tokens/app_elevation.dart';
export 'tokens/app_font_sizes.dart';
export 'tokens/app_icon_sizes.dart';
export 'tokens/app_font_weights.dart';
export 'tokens/app_opacity.dart';
export 'tokens/app_radius.dart';
export 'tokens/app_spacing.dart';
export 'typography/app_text_styles.dart';
