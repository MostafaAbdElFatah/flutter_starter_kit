import 'package:easy_localization/easy_localization.dart';

import '../../assets/localization_keys.dart';

/// Validator class for email validation
class EmailValidator {
  /// Returns a localization key describing the first validation failure, or
  /// `null` when [value] is a well-formed email (required, RFC-ish pattern,
  /// ≤254 chars total, ≤64-char local part).
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return LocalizationKeys.emailRequired.tr();
    }

    final email = value.trim();

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return LocalizationKeys.invalidEmailAddress.tr();
    }

    if (email.length > 254) {
      return LocalizationKeys.emailTooLong.tr();
    }

    final parts = email.split('@');
    if (parts[0].length > 64) {
      return LocalizationKeys.emailUsernameTooLong.tr();
    }

    return null;
  }

  /// Like [validateEmail] but treats an empty value as valid unless [required].
  static String? validateEmailOptional(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? LocalizationKeys.emailRequired.tr() : null;
    }
    return validateEmail(value);
  }

  /// Convenience boolean form of [validateEmail].
  static bool isValidEmail(String? value) {
    return validateEmail(value) == null;
  }
}
