import 'package:easy_localization/easy_localization.dart';

import '../../assets/localization_keys.dart';

/// Validator class for password validation
class PasswordValidator {
  /// Returns a localization key for the first failed rule, or `null` when
  /// [value] satisfies the configured complexity (length plus optional
  /// uppercase/lowercase/number/special-char requirements).
  static String? validatePassword(
    String? value, {
    int minLength = 8,
    bool requireUppercase = true,
    bool requireLowercase = true,
    bool requireNumber = true,
    bool requireSpecialChar = true,
  }) {
    if (value == null || value.isEmpty) {
      return LocalizationKeys.passwordRequired.tr();
    }

    if (value.length < minLength) {
      return LocalizationKeys.passwordMinLength(minLength);
    }

    if (requireUppercase && !value.contains(RegExp(r'[A-Z]'))) {
      return LocalizationKeys.passwordRequireUppercase.tr();
    }

    if (requireLowercase && !value.contains(RegExp(r'[a-z]'))) {
      return LocalizationKeys.passwordRequireLowercase.tr();
    }

    if (requireNumber && !value.contains(RegExp(r'[0-9]'))) {
      return LocalizationKeys.passwordRequireNumber.tr();
    }

    if (requireSpecialChar &&
        !value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return LocalizationKeys.passwordRequireSpecialChar.tr();
    }

    return null;
  }

  /// Validates a confirmation field: non-empty and matching [password].
  static String? validatePasswordConfirmation(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return LocalizationKeys.confirmPasswordRequired.tr();
    }

    if (value != password) {
      return LocalizationKeys.passwordsDoNotMatch.tr();
    }

    return null;
  }

  /// Scores password strength, returning one of `very_weak`, `weak`, `medium`,
  /// `strong`, `very_strong` based on length and character-class variety.
  static String getPasswordStrength(String? value) {
    final trimmedValue = value?.trim();
    if (trimmedValue == null || trimmedValue.isEmpty) return 'very_weak';

    int strength = 0;

    if (trimmedValue.length >= 8) strength++;
    if (trimmedValue.length >= 12) strength++;
    if (trimmedValue.contains(RegExp(r'[A-Z]'))) strength++;
    if (trimmedValue.contains(RegExp(r'[a-z]'))) strength++;
    if (trimmedValue.contains(RegExp(r'[0-9]'))) strength++;
    if (trimmedValue.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength++;
    if (strength <= 1) return 'very_weak';
    if (strength <= 2) return 'weak';
    if (strength <= 4) return 'medium';
    if (strength <= 5) return 'strong';
    return 'very_strong';
  }

  /// Convenience boolean form of [validatePassword] using default rules.
  static bool isValidPassword(String? value) {
    return validatePassword(value) == null;
  }
}
