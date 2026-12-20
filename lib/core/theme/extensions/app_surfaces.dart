// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Surface-related design tokens for custom layouts.
@immutable
class AppSurfaces extends ThemeExtension<AppSurfaces> {
  const AppSurfaces({
    required this.pageBackground,
    required this.sheetBackground,
    required this.cardBackground,
    required this.rowBackground,
    required this.navigationBackground,
    required this.menuBackground,
  });

  final Color pageBackground;
  final Color sheetBackground;
  final Color cardBackground;
  final Color rowBackground;
  final Color navigationBackground;
  final Color menuBackground;

  @override
  AppSurfaces copyWith({
    Color? pageBackground,
    Color? sheetBackground,
    Color? cardBackground,
    Color? rowBackground,
    Color? navigationBackground,
    Color? menuBackground,
  }) {
    return AppSurfaces(
      pageBackground: pageBackground ?? this.pageBackground,
      sheetBackground: sheetBackground ?? this.sheetBackground,
      cardBackground: cardBackground ?? this.cardBackground,
      rowBackground: rowBackground ?? this.rowBackground,
      navigationBackground: navigationBackground ?? this.navigationBackground,
      menuBackground: menuBackground ?? this.menuBackground,
    );
  }

  @override
  AppSurfaces lerp(AppSurfaces? other, double t) {
    if (other is! AppSurfaces) return this;

    return AppSurfaces(
      pageBackground: Color.lerp(pageBackground, other.pageBackground, t)!,
      sheetBackground: Color.lerp(sheetBackground, other.sheetBackground, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      rowBackground: Color.lerp(rowBackground, other.rowBackground, t)!,
      navigationBackground: Color.lerp(
        navigationBackground,
        other.navigationBackground,
        t,
      )!,
      menuBackground: Color.lerp(menuBackground, other.menuBackground, t)!,
    );
  }
}
