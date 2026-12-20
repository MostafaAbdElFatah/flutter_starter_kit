import 'package:easy_localization/easy_localization.dart';

import '../../assets/localization_keys.dart';

/// Validator class for URL validation
class UrlValidator {
  /// Returns a localization key for the first failure, or `null` when [value]
  /// is an absolute `http`/`https` URL with a valid domain, IP or `localhost`.
  static String? validateUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return LocalizationKeys.urlRequired.tr();
    }

    Uri? uri;
    try {
      uri = Uri.parse(value.trim());
    } catch (e) {
      return LocalizationKeys.invalidUrlFormat.tr();
    }

    if (!uri.hasScheme) {
      return LocalizationKeys.urlMustIncludeProtocol.tr();
    }

    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return LocalizationKeys.urlMustUseHttpProtocol.tr();
    }

    if (!uri.hasAuthority || uri.host.isEmpty) {
      return LocalizationKeys.urlMustIncludeDomain.tr();
    }

    if (!_isValidHost(uri.host)) {
      return LocalizationKeys.invalidDomainName.tr();
    }

    return null;
  }

  static bool _isValidHost(String host) {
    final hostRegex = RegExp(
      r'^([a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?\.)*'
      r'[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?$|'
      r'^localhost$|'
      r'^(\d{1,3}\.){3}\d{1,3}$',
    );
    return hostRegex.hasMatch(host);
  }

  /// Like [validateUrl] but treats an empty value as valid unless [required].
  static String? validateUrlOptional(String? value, {bool required = true}) {
    if (value == null || value.trim().isEmpty) {
      return required ? LocalizationKeys.urlRequired.tr() : null;
    }
    return validateUrl(value);
  }

  /// Convenience boolean form of [validateUrl].
  static bool isValidUrl(String? value) {
    return validateUrl(value) == null;
  }
}
