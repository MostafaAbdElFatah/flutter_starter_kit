// Third-party packages still target flutter/material.dart types rather than standalone material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Extension methods for [BuildContext]
/// Provides helpers for:
/// - Screen sizing
/// - Device type detection
/// - Keyboard control
/// - Opening web pages and map apps
extension ContextExtension on BuildContext {
  void hideKeyboard() {
    final currentFocus = FocusScope.of(this);

    if (!currentFocus.hasPrimaryFocus) {
      currentFocus.unfocus();
    }
  }

  /// Opens the given latitude & longitude in a map application.
  ///
  /// Priority:
  /// 1. Google Maps app
  /// 2. Apple Maps app
  /// 3. Any installed map app (via `geo:` scheme)
  /// 4. Google Maps web (only when [allowWebFallback] is true)
  ///
  /// Returns `true` when a launcher was invoked, `false` when no map app is
  /// available and web fallback is disabled (or also unavailable).
  Future<bool> openMap({
    required double latitude,
    required double longitude,
    bool allowWebFallback = false,
  }) async {
    final googleMapsAppUrl = Uri.parse(
      'comgooglemaps://?daddr=$latitude,$longitude&directionsmode=driving',
    );
    final appleMapsAppUrl = Uri.parse('maps://?q=$latitude,$longitude');
    final genericMapUrl = Uri.parse(
      'geo:$latitude,$longitude?q=$latitude,$longitude',
    );
    final googleMapsWebUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );

    for (final url in [googleMapsAppUrl, appleMapsAppUrl, genericMapUrl]) {
      if (await canLaunchUrl(url)) {
        return launchUrl(url);
      }
    }

    if (allowWebFallback && await canLaunchUrl(googleMapsWebUrl)) {
      return launchUrl(googleMapsWebUrl);
    }

    return false;
  }
}
