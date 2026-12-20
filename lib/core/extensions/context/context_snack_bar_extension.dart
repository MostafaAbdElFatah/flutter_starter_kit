import '../../core.dart';

/// The single place where snack bars are built and shown.
///
/// Call these from anywhere instead of talking to [ScaffoldMessenger]
/// directly, so the styling (colors, typography, shape, duration) is defined
/// once:
///
/// ```dart
/// context.showErrorSnackBar(state.errorMessage);
/// context.showSuccessSnackBar(state.message);
/// ```
extension ContextSnackBarExtension on BuildContext {
  /// Text style shared by every snack bar in the app.
  TextStyle get snackBarTextStyle => textStyles.bodySmall.copyWith(
    color: colors.textOnMedia,
    fontWeight: AppFontWeights.medium,
  );

  /// Shows an error-styled snack bar carrying [message].
  void showErrorSnackBar(String message) =>
      showAppSnackBar(message, backgroundColor: colors.error);

  /// Shows a success-styled snack bar carrying [message].
  void showSuccessSnackBar(String message) =>
      showAppSnackBar(message, backgroundColor: colors.success);

  /// Replaces any visible snack bar with one showing [message].
  ///
  /// [backgroundColor] defaults to the neutral surface color; prefer
  /// [showErrorSnackBar] / [showSuccessSnackBar] for the common cases.
  void showAppSnackBar(String message, {Color? backgroundColor}) {
    if (message.isEmpty) return;

    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: snackBarTextStyle),
          backgroundColor: backgroundColor ?? colors.textPrimary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }
}
