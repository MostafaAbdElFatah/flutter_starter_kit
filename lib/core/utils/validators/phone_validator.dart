import 'package:easy_localization/easy_localization.dart';

import '../../assets/localization_keys.dart';

/// Validator class for phone number validation
class PhoneValidator {
  /// Validates a **local** Saudi mobile number (`5XXXXXXXX` or `05XXXXXXXX`),
  /// rejecting any country-code prefix (`+966`/`966`/`00966`). Returns a
  /// localization key on failure, or `null` when valid.
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return LocalizationKeys.phoneRequired.tr();
    }

    // Remove any common formatting characters like spaces, dashes, or parentheses
    //final phone = value.trim().replaceAll(RegExp(r'[\s\-;~!@#$%^&*()<>.,"\(\)]'), '');
    final phone = value.trim().replaceAll(RegExp(r'\D'), '');

    // Saudi Arabia (KSA) mobile numbers only (LOCAL format).
    // Users should NOT enter country-code prefixes (+966 / 966 / 00966).
    // Accepted inputs (after stripping formatting):
    // - 05XXXXXXXX
    // - 5XXXXXXXX
    if (phone.startsWith('+') ||
        phone.startsWith('966') ||
        phone.startsWith('00966')) {
      return LocalizationKeys.invalidPhone.tr();
    }

    // Regex breakdown:
    // ^0?        -> Optional leading zero
    // 5\d{8}$    -> Mobile numbers start with 5 then 8 digits
    final phoneRegex = RegExp(r'^0?5\d{8}$');

    if (!phoneRegex.hasMatch(phone)) {
      return LocalizationKeys.invalidPhone.tr();
    }

    return null;
  }

  /// Like [validatePhone] but treats an empty value as valid unless [required].
  static String? validatePhoneOptional(String? value, {bool required = true}) {
    if (value == null || value.trim().isEmpty) {
      return required ? LocalizationKeys.phoneRequired.tr() : null;
    }
    return validatePhone(value);
  }

  /// Convenience boolean form of [validatePhone].
  static bool isValidPhone(String? value) {
    return validatePhone(value) == null;
  }
}
