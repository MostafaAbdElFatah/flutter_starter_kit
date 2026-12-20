/// A class that holds constant values for the application.
///
/// This class is used to store values that are not expected to change during
/// runtime, such as storage keys, route names, or other configuration values.
/// This helps to avoid magic strings and provides a centralized place for
/// all constants.
class AppConstants {
  /// The name of the application.
  static const String appName = 'Flutter Starter Kit';

  // ===========================================================================
  // Storage Keys
  // ===========================================================================

  /// The key for storing the application's locale preference.
  static const String localeKey = 'app_locale';

  /// The key for storing whether the user has completed the onboarding flow.
  static const String onboardingCompleteKey = 'onboarding_complete';

  // ===========================================================================
  // TikTok Events SDK Configuration
  // ===========================================================================

  /// Android application package name registered in TikTok Events Manager
  /// (e.g., 'com.example.bustani').
  static const String tikTokAndroidPackageName = 'com.bustani.bustani';

  /// TikTok App ID for Android from TikTok Events Manager.
  static const String tikTokAndroidAppId = '';

  /// Apple App Store ID registered in TikTok Events Manager (e.g., '123456789').
  static const String tikTokIosAppStoreId = '';

  /// TikTok App ID for iOS from TikTok Events Manager.
  static const String tikTokIosAppId = '';
}
