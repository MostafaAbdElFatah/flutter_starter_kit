// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../tokens/app_font_sizes.dart';
import '../tokens/app_font_weights.dart';

/// ============================================================================
///                               AppTextStyles
/// ============================================================================
///
/// Layer 1 — Semantic typography, delivered as a [ThemeExtension].
///
/// Each field names a **role in the UI's information hierarchy** (`pageTitle`,
/// `caption`), never a widget (`profileScreenHeader`) and never a raw value
/// (`bold16`). A screen with fifty widgets should still only touch these nine
/// roles — that is what keeps hundreds of widgets restyleable from one file.
///
/// Every style is **color-free**: color is a theming concern and is applied by
/// the theme (via `TextTheme.apply`) or at the call site from
/// `context.colors`. This is what lets the same type scale serve Light and
/// Dark without duplication.
///
/// Access via `context.textStyles` or the per-role shortcuts
/// (`context.pageTitle`, `context.body`, …).
///
/// Example usage:
/// ```dart
/// Text('Riyadh', style: context.cardTitle);
/// Text('Open now', style: context.caption
///     .copyWith(color: context.colors.success));
/// ```
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  /// Screen-level heading — one per page.
  final TextStyle pageTitle;

  /// Heading of a section within a page.
  final TextStyle sectionTitle;

  /// Title inside a card, list tile, or dialog.
  final TextStyle cardTitle;

  /// Default paragraph / reading text.
  final TextStyle body;

  /// Secondary reading text — subtitles, descriptions.
  final TextStyle bodySmall;

  /// Smallest text — timestamps, helper text, metadata.
  final TextStyle caption;

  /// Text inside buttons and tappable chips.
  final TextStyle button;

  /// Validation and failure messages (color applied from `colors.error`).
  final TextStyle errorText;

  /// Inline tappable text (color applied from `colors.link`).
  final TextStyle link;

  const AppTextStyles({
    required this.pageTitle,
    required this.sectionTitle,
    required this.cardTitle,
    required this.body,
    required this.bodySmall,
    required this.caption,
    required this.button,
    required this.errorText,
    required this.link,
  });

  /// The canonical scale: Cairo family, sizes and weights from the token
  /// layer, line heights tuned per role (tighter for headings, looser for
  /// reading text). Change the app's entire typography here.
  static const AppTextStyles standard = AppTextStyles(
    pageTitle: TextStyle(
      fontFamily: AppFontFamilies.primary,
      fontSize: AppFontSizes.xxxl,
      fontWeight: AppFontWeights.bold,
      height: 1.2,
    ),
    sectionTitle: TextStyle(
      fontFamily: AppFontFamilies.primary,
      fontSize: AppFontSizes.xxl,
      fontWeight: AppFontWeights.semiBold,
      height: 1.25,
    ),
    cardTitle: TextStyle(
      fontFamily: AppFontFamilies.primary,
      fontSize: AppFontSizes.xl,
      fontWeight: AppFontWeights.semiBold,
      height: 1.3,
    ),
    body: TextStyle(
      fontFamily: AppFontFamilies.primary,
      fontSize: AppFontSizes.lg,
      fontWeight: AppFontWeights.regular,
      height: 1.45,
    ),
    bodySmall: TextStyle(
      fontFamily: AppFontFamilies.primary,
      fontSize: AppFontSizes.md,
      fontWeight: AppFontWeights.regular,
      height: 1.4,
    ),
    caption: TextStyle(
      fontFamily: AppFontFamilies.primary,
      fontSize: AppFontSizes.sm,
      fontWeight: AppFontWeights.regular,
      height: 1.35,
    ),
    button: TextStyle(
      fontFamily: AppFontFamilies.primary,
      fontSize: AppFontSizes.md,
      fontWeight: AppFontWeights.semiBold,
      height: 1.2,
    ),
    errorText: TextStyle(
      fontFamily: AppFontFamilies.primary,
      fontSize: AppFontSizes.sm,
      fontWeight: AppFontWeights.medium,
      height: 1.35,
    ),
    link: TextStyle(
      fontFamily: AppFontFamilies.primary,
      fontSize: AppFontSizes.lg,
      fontWeight: AppFontWeights.medium,
      height: 1.45,
      decoration: TextDecoration.underline,
    ),
  );

  /// Projects the semantic roles onto the Material 3 [TextTheme] slots so
  /// stock Material widgets ([AppBar], [ListTile], [TextField], dialogs…)
  /// render with the design system's type scale automatically.
  ///
  /// The mapping is the contract between our vocabulary and Material's:
  /// change it here and every Material widget follows.
  TextTheme toTextTheme() {
    return TextTheme(
      displayLarge: pageTitle,
      displayMedium: pageTitle,
      displaySmall: sectionTitle,
      headlineLarge: pageTitle,
      headlineMedium: sectionTitle,
      headlineSmall: sectionTitle,
      titleLarge: cardTitle,
      titleMedium: cardTitle,
      titleSmall: bodySmall,
      bodyLarge: body,
      bodyMedium: bodySmall,
      bodySmall: caption,
      labelLarge: button,
      labelMedium: caption,
      labelSmall: caption,
    );
  }

  @override
  AppTextStyles copyWith({
    TextStyle? pageTitle,
    TextStyle? sectionTitle,
    TextStyle? cardTitle,
    TextStyle? body,
    TextStyle? bodySmall,
    TextStyle? caption,
    TextStyle? button,
    TextStyle? errorText,
    TextStyle? link,
  }) {
    return AppTextStyles(
      pageTitle: pageTitle ?? this.pageTitle,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      cardTitle: cardTitle ?? this.cardTitle,
      body: body ?? this.body,
      bodySmall: bodySmall ?? this.bodySmall,
      caption: caption ?? this.caption,
      button: button ?? this.button,
      errorText: errorText ?? this.errorText,
      link: link ?? this.link,
    );
  }

  @override
  AppTextStyles lerp(ThemeExtension<AppTextStyles>? other, double t) {
    if (other is! AppTextStyles) return this;
    return AppTextStyles(
      pageTitle: TextStyle.lerp(pageTitle, other.pageTitle, t)!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      errorText: TextStyle.lerp(errorText, other.errorText, t)!,
      link: TextStyle.lerp(link, other.link, t)!,
    );
  }
}
