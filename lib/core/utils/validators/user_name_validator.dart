import 'package:easy_localization/easy_localization.dart';

import '../../assets/localization_keys.dart';

/// Validator class for username validation
class UsernameValidator {
  /// Returns a localization key for the first failure, or `null` when [value]
  /// is within [minLength]–[maxLength], starts with a letter, and only uses
  /// letters plus optionally digits/underscores per [allowNumbers]/
  /// [allowUnderscores].
  static String? validateUsername(
    String? value, {
    int minLength = 3,
    int maxLength = 20,
    bool allowNumbers = true,
    bool allowUnderscores = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return LocalizationKeys.usernameRequired.tr();
    }

    final username = value.trim();

    if (username.length < minLength) {
      return LocalizationKeys.usernameMinLength(minLength);
    }

    if (username.length > maxLength) {
      return LocalizationKeys.usernameMaxLength(maxLength);
    }

    String pattern = r'^[a-zA-Z]';
    if (allowNumbers && allowUnderscores) {
      pattern += r'[a-zA-Z0-9_]*$';
    } else if (allowNumbers) {
      pattern += r'[a-zA-Z0-9]*$';
    } else if (allowUnderscores) {
      pattern += r'[a-zA-Z_]*$';
    } else {
      pattern += r'[a-zA-Z]*$';
    }

    final usernameRegex = RegExp(pattern);

    if (!usernameRegex.hasMatch(username)) {
      return LocalizationKeys.usernameInvalidCharacters(
        allowNumbers: allowNumbers,
        allowUnderscores: allowUnderscores,
      ).tr();
    }

    return null;
  }

  /// Validates only length (and required-ness), skipping the character-set
  /// rules of [validateUsername].
  static String? validateUsernameLength(
    String? value, {
    bool required = true,
    int minLength = 3,
    int maxLength = 20,
  }) {
    final username = value?.trim();

    if (username == null || username.isEmpty) {
      return required ? LocalizationKeys.usernameRequired.tr() : null;
    }

    if (username.length < minLength) {
      return LocalizationKeys.usernameMinLength(minLength);
    }

    if (username.length > maxLength) {
      return LocalizationKeys.usernameMaxLength(maxLength);
    }

    return null;
  }

  /// Like [validateUsername] but treats an empty value as valid unless
  /// [required].
  static String? validateUsernameOptional(
    String? value, {
    bool required = true,
    int minLength = 3,
    int maxLength = 20,
  }) {
    if (value == null || value.trim().isEmpty) {
      return required ? LocalizationKeys.usernameRequired.tr() : null;
    }
    return validateUsername(value, minLength: minLength, maxLength: maxLength);
  }

  /// Convenience boolean form of [validateUsername].
  static bool isValidUsername(String? value) {
    return validateUsername(value) == null;
  }
}
