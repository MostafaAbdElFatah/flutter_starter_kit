import 'package:firebase_core/firebase_core.dart';
import 'package:injectable/injectable.dart';

import '../../utils/log.dart';

/// Central Firebase bootstrap service.
///
/// This keeps Firebase initialization in one place so feature services
/// (messaging, analytics, crashlytics) can safely call [init] or [tryInit]
/// multiple times without redundant setup or repeated log spam when platform
/// configuration files are not yet added.
@lazySingleton
class FirebaseService {
  bool _initialized = false;
  bool _unavailable = false;

  /// Whether a default [FirebaseApp] is initialized and ready for use.
  bool get isInitialized => _initialized || Firebase.apps.isNotEmpty;

  /// Whether native Firebase configuration is missing on the current target.
  bool get isUnavailable => _unavailable;

  /// Initializes Firebase once and returns the active [FirebaseApp].
  Future<FirebaseApp> init() async {
    if (_initialized && Firebase.apps.isNotEmpty) {
      return Firebase.app();
    }

    final app = Firebase.apps.isEmpty
        ? await Firebase.initializeApp()
        : Firebase.app();
    _initialized = true;
    _unavailable = false;
    return app;
  }

  /// Attempts to initialize Firebase once, returning `true` when ready and
  /// `false` if native Firebase configuration is not set up yet.
  Future<bool> tryInit() async {
    if (isInitialized) {
      _initialized = true;
      return true;
    }
    if (_unavailable) return false;

    try {
      await init();
      return true;
    } on FirebaseException catch (error) {
      _unavailable = true;
      Log.warning(
        '[FirebaseService] Firebase is not configured for this platform yet '
        '(${error.code}). Add GoogleService-Info.plist / google-services.json '
        'or run `flutterfire configure` to enable Firebase services.',
      );
      return false;
    } catch (error) {
      _unavailable = true;
      Log.warning(
        '[FirebaseService] Skipping Firebase initialization ($error).',
      );
      return false;
    }
  }
}
