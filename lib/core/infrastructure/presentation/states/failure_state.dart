import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../extensions/context/context_snack_bar_extension.dart';

/// Represents a state that contains an error message.
///
/// States implementing this interface will automatically trigger
/// the application's failure dialog when used with
/// [buildErrorListener].
abstract class FailureState {
  /// The error message displayed to the user.
  String get errorMessage;
}

/// Creates a reusable [BlocListener] that handles failure states.
///
/// If the emitted state implements [FailureState], a failure dialog
/// is automatically displayed using
/// `context.openFailureDialog(state.errorMessage)`.
///
/// An optional [onState] callback can be provided to perform additional
/// actions whenever a new state is emitted.
///
/// The optional [listenWhen] callback controls whether the listener
/// should react to a particular state transition.
///
/// Example:
/// ```dart
/// buildErrorBlocListener<LoginCubit, LoginState>(
///   onState: (context, state) {
///     if (state is LoginSuccess) {
///       context.goToHome();
///     }
///   },
/// )
/// ```
BlocListener<B, S> buildErrorBlocListener<B extends StateStreamable<S>, S>({
  /// Called after the default failure handling has completed.
  void Function(BuildContext context, S state)? onState,

  /// Determines whether the listener should respond to a state change.
  bool Function(S previous, S current)? listenWhen,
}) => BlocListener<B, S>(
  listenWhen: listenWhen,
  listener: buildErrorListener(onState: onState),
);

/// A reusable listener that handles failure states consistently.
///
/// If [state] implements [FailureState], a failure [SnackBar] is displayed
/// automatically using the state's [FailureState.errorMessage].
///
/// An optional [onState] callback can be provided to perform additional
/// actions after the default failure handling has completed.
///
/// This listener can be used with both [BlocListener] and [BlocConsumer].
///
/// Example with [BlocListener]:
/// ```dart
/// BlocListener<CommonCubit, CommonState>(
///   listener: failure.buildErrorListener<CommonState>(),
///   child: const MyWidget(),
/// );
/// ```
///
/// Example with [BlocConsumer]:
/// ```dart
/// BlocConsumer<CommonCubit, CommonState>(
///   listener: failure.buildErrorListener<CommonState>(
///     onState: (context, state) {
///       if (state is CommonSuccess) {
///         context.goToHome();
///       }
///     },
///   ),
///   builder: (context, state) {
///     return const MyWidget();
///   },
/// );
/// ```
BlocWidgetListener<S> buildErrorListener<S>({
  /// Called after the default failure handling has completed.
  ///
  /// Use this callback to perform additional actions based on the emitted
  /// state, such as navigation or displaying another UI element.
  void Function(BuildContext context, S state)? onState,
}) => (context, state) {
  if (state is FailureState) {
    context.showErrorSnackBar(state.errorMessage);
  }

  onState?.call(context, state);
};
