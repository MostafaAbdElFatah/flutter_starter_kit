// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Elevation tokens aligned with Material 3 elevation levels.
@immutable
class AppElevation extends ThemeExtension<AppElevation> {
  const AppElevation({
    required this.level0,
    required this.level1,
    required this.level2,
    required this.level3,
    required this.level4,
    required this.level5,
    required this.card,
    required this.dialog,
    required this.fab,
    required this.appBar,
    required this.bottomSheet,
  });

  final double level0;
  final double level1;
  final double level2;
  final double level3;
  final double level4;
  final double level5;
  final double card;
  final double dialog;
  final double fab;
  final double appBar;
  final double bottomSheet;

  /// Shared elevation scale for all themes.
  static const standard = AppElevation(
    level0: 0,
    level1: 1,
    level2: 3,
    level3: 6,
    level4: 8,
    level5: 12,
    card: 1,
    dialog: 6,
    fab: 6,
    appBar: 0,
    bottomSheet: 4,
  );

  @override
  AppElevation copyWith({
    double? level0,
    double? level1,
    double? level2,
    double? level3,
    double? level4,
    double? level5,
    double? card,
    double? dialog,
    double? fab,
    double? appBar,
    double? bottomSheet,
  }) {
    return AppElevation(
      level0: level0 ?? this.level0,
      level1: level1 ?? this.level1,
      level2: level2 ?? this.level2,
      level3: level3 ?? this.level3,
      level4: level4 ?? this.level4,
      level5: level5 ?? this.level5,
      card: card ?? this.card,
      dialog: dialog ?? this.dialog,
      fab: fab ?? this.fab,
      appBar: appBar ?? this.appBar,
      bottomSheet: bottomSheet ?? this.bottomSheet,
    );
  }

  @override
  AppElevation lerp(AppElevation? other, double t) {
    if (other is! AppElevation) return this;

    return AppElevation(
      level0: _lerpDouble(level0, other.level0, t),
      level1: _lerpDouble(level1, other.level1, t),
      level2: _lerpDouble(level2, other.level2, t),
      level3: _lerpDouble(level3, other.level3, t),
      level4: _lerpDouble(level4, other.level4, t),
      level5: _lerpDouble(level5, other.level5, t),
      card: _lerpDouble(card, other.card, t),
      dialog: _lerpDouble(dialog, other.dialog, t),
      fab: _lerpDouble(fab, other.fab, t),
      appBar: _lerpDouble(appBar, other.appBar, t),
      bottomSheet: _lerpDouble(bottomSheet, other.bottomSheet, t),
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}
