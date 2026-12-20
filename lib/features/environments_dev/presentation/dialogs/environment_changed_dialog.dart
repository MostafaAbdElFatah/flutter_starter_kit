// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../../core/assets/localization_keys.dart';

/// A dialog that informs the user that the application environment has changed.
///
/// This dialog is shown after the user selects a new environment, confirming that
/// the change has been applied.
Future<void> showEnvironmentChangedDialog(
  BuildContext context, {
  required String envName,
  required VoidCallback onRestart,
}) async {
  return showDialog(
    context: context,
    barrierDismissible: false, // User must acknowledge the change.
    builder: (context) => AlertDialog(
      title: Text(LocalizationKeys.environmentChanged.localized()),
      content: Text(LocalizationKeys.switchedToEnv(envName)),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onRestart();
          },
          child: Text(LocalizationKeys.ok.localized()),
        ),
      ],
    ),
  );
}
