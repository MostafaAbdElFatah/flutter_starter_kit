import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:flutter/widgets.dart';
import 'package:tiktok_events_sdk/tiktok_events_sdk.dart';

import '../../utils/log.dart';
import '../firebase/firebase_analytics_service.dart';
import 'tiktok_analytics_service.dart';

/// Unified analytics facade dispatching events to both Firebase Analytics
/// and TikTok Events SDK.
@lazySingleton
class AnalyticsService {
  AnalyticsService({
    required FirebaseAnalyticsService firebaseAnalyticsService,
    required TikTokAnalyticsService tikTokAnalyticsService,
  }) : _firebase = firebaseAnalyticsService,
       _tiktok = tikTokAnalyticsService;

  final FirebaseAnalyticsService _firebase;
  final TikTokAnalyticsService _tiktok;

  FirebaseAnalyticsService get firebase => _firebase;
  TikTokAnalyticsService get tiktok => _tiktok;

  /// A [NavigatorObserver] that automatically records route transitions
  /// across all configured analytics providers.
  NavigatorObserver get navigatorObserver => _AnalyticsNavigatorObserver(this);

  /// Initializes all configured analytics SDKs safely.
  Future<void> init() async {
    await Future.wait<void>([_safeInitFirebase(), _tiktok.init()]);
  }

  Future<void> _safeInitFirebase() async {
    try {
      await _firebase.init();
    } catch (error, stackTrace) {
      Log.error(
        '[FirebaseAnalytics init skipped/failed]',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Enables or disables analytics collection across all providers.
  Future<void> setEnabled(bool enabled) async {
    await Future.wait<void>([
      _firebase.setEnabled(enabled),
      _tiktok.setEnabled(enabled),
    ]);
  }

  /// Associates subsequent analytics events with an authenticated user.
  Future<void> identifyUser({
    required String userId,
    String? userName,
    String? email,
    String? phoneNumber,
  }) async {
    await Future.wait<void>([
      _firebase.setUserId(userId),
      _tiktok.identifyUser(
        externalId: userId,
        userName: userName,
        email: email,
        phoneNumber: phoneNumber,
      ),
    ]);
  }

  /// Clears user identity on sign-out.
  Future<void> clearUser() async {
    await Future.wait<void>([_firebase.setUserId(null), _tiktok.logout()]);
  }

  /// Sets a user property in Firebase Analytics.
  Future<void> setUserProperty({required String name, String? value}) {
    return _firebase.setUserProperty(name: name, value: value);
  }

  /// Logs a custom event to both Firebase Analytics and TikTok Events SDK.
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    await Future.wait<void>([
      _firebase.logEvent(name: name, parameters: parameters),
      _tiktok.logEvent(
        name: name,
        parameters: parameters != null
            ? Map<String, dynamic>.from(parameters)
            : null,
      ),
    ]);
  }

  /// Logs a screen view across Firebase Analytics and TikTok Events SDK.
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await Future.wait<void>([
      _firebase.logScreenView(screenName: screenName, screenClass: screenClass),
      _tiktok.logEvent(
        name: TTEventType.viewContent.name,
        eventType: TTEventType.viewContent,
        properties: EventProperties(
          contentName: screenName,
          contentType: screenClass ?? 'screen',
        ),
      ),
    ]);
  }

  /// Logs a user login event.
  Future<void> logLogin({String? method}) async {
    final params = <String, Object>{'method': ?method};
    await Future.wait<void>([
      _firebase.logEvent(
        name: 'login',
        parameters: params.isEmpty ? null : params,
      ),
      _tiktok.logStandardEvent(
        BaseEventName.login,
        properties: method != null
            ? EventProperties(customProperties: {'method': method})
            : null,
      ),
    ]);
  }

  /// Logs a user registration / sign-up event.
  Future<void> logSignUp({String? method}) async {
    final params = <String, Object>{'method': ?method};
    await Future.wait<void>([
      _firebase.logEvent(
        name: 'sign_up',
        parameters: params.isEmpty ? null : params,
      ),
      _tiktok.logStandardEvent(
        BaseEventName.registration,
        properties: method != null
            ? EventProperties(customProperties: {'method': method})
            : null,
      ),
    ]);
  }

  /// Logs a purchase event across Firebase Analytics and TikTok Events SDK.
  Future<void> logPurchase({
    required double value,
    required CurrencyCode currency,
    String? contentId,
    String? contentName,
    String? contentType,
    int? quantity,
    String? transactionId,
  }) async {
    final currencyCode = currency.name.toUpperCase();
    await Future.wait<void>([
      _firebase.logEvent(
        name: 'purchase',
        parameters: <String, Object>{
          'value': value,
          'currency': currencyCode,
          'transaction_id': ?transactionId,
          'item_id': ?contentId,
          'item_name': ?contentName,
        },
      ),
      _tiktok.logEvent(
        name: TTEventType.purchase.name,
        eventType: TTEventType.purchase,
        eventId: transactionId,
        properties: EventProperties(
          value: value,
          currency: currency,
          contentId: contentId,
          contentName: contentName,
          contentType: contentType,
          quantity: quantity,
        ),
      ),
    ]);
  }
}

class _AnalyticsNavigatorObserver extends NavigatorObserver {
  _AnalyticsNavigatorObserver(this._analyticsService);

  final AnalyticsService _analyticsService;

  void _trackRoute(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name == null || name.isEmpty) return;

    unawaited(
      _analyticsService.logScreenView(
        screenName: name,
        screenClass: route.runtimeType.toString(),
      ),
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _trackRoute(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _trackRoute(newRoute);
  }
}
