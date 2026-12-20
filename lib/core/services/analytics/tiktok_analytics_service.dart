import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:tiktok_events_sdk/tiktok_events_sdk.dart';

import '../../constants/app_constants.dart';
import '../../utils/log.dart';

/// Complete wrapper around [TikTokEventsSdk] for centralized initialization,
/// consent/tracking control, user identification, standard & custom events,
/// deferred deep links, and IAP reporting.
@lazySingleton
class TikTokAnalyticsService {
  bool _initialized = false;
  bool _missingConfigWarned = false;

  bool get isInitialized => _initialized;

  /// Initializes the TikTok Events SDK.
  ///
  /// Requires valid TikTok Events Manager credentials in [AppConstants]
  /// (or passed directly as arguments).
  Future<void> init({
    String? androidAppId,
    String? tikTokAndroidId,
    String? iosAppId,
    String? tiktokIosId,
    bool isDebugMode = kDebugMode,
    TikTokAndroidOptions androidOptions = const TikTokAndroidOptions(),
    TikTokIosOptions iosOptions = const TikTokIosOptions(),
  }) async {
    if (_initialized) return;

    final resolvedAndroidAppId =
        androidAppId ?? AppConstants.tikTokAndroidPackageName;
    final resolvedTikTokAndroidId =
        tikTokAndroidId ?? AppConstants.tikTokAndroidAppId;
    final resolvedIosAppId = iosAppId ?? AppConstants.tikTokIosAppStoreId;
    final resolvedTikTokIosId = tiktokIosId ?? AppConstants.tikTokIosAppId;

    final isAndroidTarget = defaultTargetPlatform == TargetPlatform.android;
    final isIosTarget = defaultTargetPlatform == TargetPlatform.iOS;

    final missingCurrentPlatformConfig =
        (isAndroidTarget &&
            (resolvedAndroidAppId.isEmpty ||
                resolvedTikTokAndroidId.isEmpty)) ||
        (isIosTarget &&
            (resolvedIosAppId.isEmpty || resolvedTikTokIosId.isEmpty)) ||
        (!isAndroidTarget && !isIosTarget);

    if (missingCurrentPlatformConfig) {
      if (!_missingConfigWarned) {
        _missingConfigWarned = true;
        Log.warning(
          '[TikTokAnalyticsService] TikTok App IDs are not set in AppConstants '
          '(tikTokAndroidAppId / tikTokIosAppStoreId / tikTokIosAppId). '
          'Add your TikTok Events Manager IDs in lib/core/constants/app_constants.dart to activate TikTok tracking.',
        );
      }
      return;
    }

    try {
      await TikTokEventsSdk.initSdk(
        androidAppId: resolvedAndroidAppId,
        tikTokAndroidId: resolvedTikTokAndroidId,
        iosAppId: resolvedIosAppId,
        tiktokIosId: resolvedTikTokIosId,
        isDebugMode: isDebugMode,
        androidOptions: androidOptions,
        iosOptions: iosOptions,
        logLevel: isDebugMode ? TikTokLogLevel.debug : TikTokLogLevel.info,
      );
      _initialized = true;

      if (isDebugMode) {
        final testCode = await getTestEventCode();
        if (testCode != null && testCode.isNotEmpty) {
          Log.info('[TikTokAnalyticsService] Test Event Code: $testCode');
        }
      }
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics init failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Starts sending events when `disableAutoStart: true` was passed in [TikTokAndroidOptions].
  Future<void> startTrack() async {
    await init();
    if (!_initialized) return;

    try {
      await TikTokEventsSdk.startTrack();
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics startTrack failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> setEnabled(bool enabled) async {
    await init();
    if (!_initialized) return;

    try {
      await TikTokEventsSdk.setTrackingEnabled(enabled: enabled);
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics setEnabled failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<bool> isTrackingEnabled() async {
    if (!_initialized) return false;

    try {
      return await TikTokEventsSdk.isTrackingEnabled();
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics isTrackingEnabled failed]',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<void> identifyUser({
    required String externalId,
    String? userName,
    String? email,
    String? phoneNumber,
  }) async {
    await init();
    if (!_initialized) return;

    try {
      await TikTokEventsSdk.identify(
        identifier: TikTokIdentifier(
          externalId: externalId,
          externalUserName: userName,
          email: email,
          phoneNumber: phoneNumber,
        ),
      );
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics identifyUser failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> logout() async {
    if (!_initialized) return;

    try {
      await TikTokEventsSdk.logout();
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics logout failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> logEvent({
    required String name,
    TTEventType eventType = TTEventType.none,
    EventProperties? properties,
    Map<String, dynamic>? parameters,
    String? eventId,
  }) async {
    await init();
    if (!_initialized) return;

    final resolvedProperties =
        properties ??
        (parameters != null && parameters.isNotEmpty
            ? EventProperties(customProperties: parameters)
            : null);

    try {
      await TikTokEventsSdk.logEvent(
        event: TikTokEvent(
          eventName: name,
          eventType: eventType,
          properties: resolvedProperties,
          eventId: eventId,
        ),
      );
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics logEvent failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> logStandardEvent(
    BaseEventName event, {
    EventProperties? properties,
    String? eventId,
  }) {
    return logEvent(
      name: event.value,
      properties: properties,
      eventId: eventId,
    );
  }

  Future<void> logViewContent({
    String? contentId,
    String? contentName,
    String? contentType,
    double? price,
    CurrencyCode? currency,
  }) {
    return logEvent(
      name: TTEventType.viewContent.name,
      eventType: TTEventType.viewContent,
      properties: EventProperties(
        contentId: contentId,
        contentName: contentName,
        contentType: contentType,
        price: price,
        currency: currency,
      ),
    );
  }

  Future<void> logAddToCart({
    String? contentId,
    String? contentName,
    String? contentType,
    int? quantity,
    double? price,
    double? value,
    CurrencyCode? currency,
  }) {
    return logEvent(
      name: TTEventType.addToCart.name,
      eventType: TTEventType.addToCart,
      properties: EventProperties(
        contentId: contentId,
        contentName: contentName,
        contentType: contentType,
        quantity: quantity,
        price: price,
        value: value,
        currency: currency,
      ),
    );
  }

  Future<void> logAddToWishlist({
    String? contentId,
    String? contentName,
    String? contentType,
    double? price,
    CurrencyCode? currency,
  }) {
    return logEvent(
      name: TTEventType.addToWishlist.name,
      eventType: TTEventType.addToWishlist,
      properties: EventProperties(
        contentId: contentId,
        contentName: contentName,
        contentType: contentType,
        price: price,
        currency: currency,
      ),
    );
  }

  Future<void> logCheckout({
    double? value,
    CurrencyCode? currency,
    int? quantity,
    String? contentId,
    String? contentName,
  }) {
    return logEvent(
      name: TTEventType.checkout.name,
      eventType: TTEventType.checkout,
      properties: EventProperties(
        value: value,
        currency: currency,
        quantity: quantity,
        contentId: contentId,
        contentName: contentName,
      ),
    );
  }

  Future<void> logPurchase({
    required double value,
    required CurrencyCode currency,
    String? contentId,
    String? contentName,
    String? contentType,
    int? quantity,
    String? eventId,
  }) {
    return logEvent(
      name: TTEventType.purchase.name,
      eventType: TTEventType.purchase,
      eventId: eventId,
      properties: EventProperties(
        value: value,
        currency: currency,
        contentId: contentId,
        contentName: contentName,
        contentType: contentType,
        quantity: quantity,
      ),
    );
  }

  /// Reports a Google Play Billing purchase directly to TikTok (Android only).
  Future<void> trackGooglePlayPurchase({
    required String purchaseJson,
    required String skuDetailsJson,
    String? eventId,
  }) async {
    await init();
    if (!_initialized) return;

    try {
      await TikTokEventsSdk.trackGooglePlayPurchase(
        purchaseJson: purchaseJson,
        skuDetailsJson: skuDetailsJson,
        eventId: eventId,
      );
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics trackGooglePlayPurchase failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Fetches the deferred deep link of the TikTok ad that led to the app install.
  Future<Uri?> fetchDeferredDeepLink() async {
    await init();
    if (!_initialized) return null;

    try {
      return await TikTokEventsSdk.fetchDeferredDeepLink();
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics fetchDeferredDeepLink failed]',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Returns the debug test event code for TikTok Events Manager (only available when `isDebugMode: true`).
  Future<String?> getTestEventCode() async {
    try {
      return await TikTokEventsSdk.getTestEventCode();
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics getTestEventCode failed]',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Returns the iOS IDFA when ATT permission is granted (returns `null` on Android).
  Future<String?> getIdfa() async {
    if (!_initialized) return null;

    try {
      return await TikTokEventsSdk.getIdfa();
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics getIdfa failed]',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> updateAccessToken(String accessToken) async {
    if (!_initialized) return;

    try {
      await TikTokEventsSdk.updateAccessToken(accessToken: accessToken);
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics updateAccessToken failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> setCustomUserAgent(String userAgent) async {
    if (!_initialized) return;

    try {
      await TikTokEventsSdk.setCustomUserAgent(userAgent: userAgent);
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics setCustomUserAgent failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> flush() async {
    if (!_initialized) return;

    try {
      await TikTokEventsSdk.flush();
    } catch (error, stackTrace) {
      Log.error(
        '[TikTokAnalytics flush failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
