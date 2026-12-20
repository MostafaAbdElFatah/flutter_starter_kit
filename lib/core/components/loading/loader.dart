import '../../core.dart';

/// Full-screen translucent modal overlay displaying an orbit loading spinner.
///
/// Example usage:
/// ```dart
/// Loader.show(context);
/// Loader.dismiss(context);
/// ```
class Loader extends StatelessWidget {
  /// Whether tapping the scrim dismisses the loader route.
  final bool dismissible;

  /// Creates a [Loader] modal overlay.
  const Loader({super.key, required this.dismissible});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColorTokens.black38,
        body: InkWell(
          onTap: dismissible ? () => Navigator.of(context).pop() : null,
          child: Center(
            child: OrbitLoadingView(
              colors: [
                context.colors.onPrimary,
                context.colors.onPrimary,
                context.colors.primary,
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Dismisses the active [Loader] route from [context].
  static void dismiss(BuildContext context) => Navigator.pop(context);

  /// Pushes a translucent [Loader] route onto [context]'s navigator.
  static Future<T?> show<T>(BuildContext context, {bool dismissible = false}) =>
      Navigator.of(context).push<T>(
        PageRouteBuilder<T>(
          opaque: false,
          pageBuilder: (BuildContext context, _, _) =>
              Loader(dismissible: dismissible),
        ),
      );
}
