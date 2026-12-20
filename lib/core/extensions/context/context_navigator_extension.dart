import '../../common/dialog_guard.dart';
import '../../core.dart';
import '../../di/injection.dart' as di;

/// Extension methods on [BuildContext] for modal dialogs and bottom sheets.
///
/// Routes modal presentations through [DialogGuard] and applies design-system
/// defaults consistently across screens.
///
/// Example usage:
/// ```dart
/// await context.openFailureDialog(state.errorMessage);
/// ```
extension BuildContextx on BuildContext {
  /// Displays a modal dialog styled for failure or error states.
  ///
  /// Wraps [openAdaptiveDialog] with [AlertType.failure] and a localized
  /// cancel label.
  Future<T?> openFailureDialog<T>(
    String message, {
    OpenMode mode = OpenMode.drops,
  }) => openAdaptiveDialog(
    AdaptiveDialogOptions(
      message: message,
      imageType: AlertType.failure,
      confirmLabel: LocalizationKeys.cancel.tr(),
    ),
    mode: mode,
  );

  /// Displays a custom modal dialog coordinated through [DialogGuard].
  Future<T?> openDialog<T>({
    required Widget child,
    bool barrierDismissible = true,
    OpenMode mode = OpenMode.drops,
  }) => di.dialogGuard.show<T>(
    mode: mode,
    open: () {
      final dialogContext = mode == OpenMode.stacks
          ? Navigator.of(this, rootNavigator: true).overlay?.context ?? this
          : this;
      return showDialog<T>(
        context: dialogContext,
        barrierDismissible: barrierDismissible,
        useRootNavigator: true,
        builder: (_) => child,
      );
    },
    closeActive: () async {
      final navigator = Navigator.of(this, rootNavigator: true);
      await navigator.maybePop();
    },
  );

  /// Displays a modal bottom sheet using design-system surface defaults.
  Future<T?> openModalBottomSheet<T>({
    bool isDismissible = true,
    bool isScrollControlled = false,
    bool useRootNavigator = false,
    Color? backgroundColor,
    ShapeBorder? shape = const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(20),
        topLeft: Radius.circular(20),
      ),
    ),
    required Widget child,
  }) => showModalBottomSheet<T>(
    shape: shape,
    context: this,
    isDismissible: isDismissible,
    useRootNavigator: useRootNavigator,
    isScrollControlled: isScrollControlled,
    backgroundColor: backgroundColor ?? colors.surface,
    builder: (_) => child,
  );
}
