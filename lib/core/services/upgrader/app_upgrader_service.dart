import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';

/// Custom [Upgrader] that treats every available store update as mandatory
/// when [forceUpdate] is `true`.
///
/// By overriding [blocked] to return `true` whenever a newer store version is
/// detected:
/// - "Ignore" and "Later" buttons are hidden.
/// - Tapping "Update Now" opens the store without dismissing the dialog, so
///   returning to the app without updating keeps the user blocked.
/// - Alert throttling (`durationUntilAlertAgain`) is bypassed.
class ForceUpgrader extends Upgrader {
  ForceUpgrader({
    this.forceUpdate = true,
    super.countryCode,
    super.languageCode,
    super.minAppVersion,
    super.debugLogging = kDebugMode,
    super.debugDisplayAlways = false,
    super.checkOnResume = true,
    super.durationUntilAlertAgain = Duration.zero,
    super.messages,
    super.willDisplayUpgrade,
  });

  /// Whether any newer store version should block the user until updated.
  final bool forceUpdate;

  @override
  bool blocked() =>
      forceUpdate ? (isUpdateAvailable() || super.blocked()) : super.blocked();
}

/// Injectable service managing the app-wide [ForceUpgrader] instance.
@lazySingleton
class AppUpgraderService {
  AppUpgraderService() : upgrader = ForceUpgrader();

  final ForceUpgrader upgrader;
}

/// Wraps [child] in a non-dismissible [UpgradeAlert] that forces the user
/// to update when a newer version is available in the App Store or Play Store.
class ForceUpgradeWrapper extends StatelessWidget {
  const ForceUpgradeWrapper({
    super.key,
    required this.upgrader,
    required this.navigatorKey,
    required this.child,
  });

  final Upgrader upgrader;
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isApple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;

    return UpgradeAlert(
      upgrader: upgrader,
      navigatorKey: navigatorKey,
      barrierDismissible: false,
      showIgnore: false,
      showLater: false,
      shouldPopScope: () => false,
      dialogStyle: isApple
          ? UpgradeDialogStyle.cupertino
          : UpgradeDialogStyle.material,
      child: child,
    );
  }
}
