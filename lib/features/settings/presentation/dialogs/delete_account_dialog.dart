// Add this method to your widget class
// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../../core/assets/localization_keys.dart';

void showDeleteAccountDialog(
  BuildContext context, {
  required VoidCallback deleteAccount,
}) {
  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(
          LocalizationKeys.deleteAccount.localized(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          LocalizationKeys.deleteAccountWarning.localized(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              LocalizationKeys.cancel.localized(),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              deleteAccount();
            },
            child: Text(
              LocalizationKeys.delete.localized(),
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
    },
  );
}
