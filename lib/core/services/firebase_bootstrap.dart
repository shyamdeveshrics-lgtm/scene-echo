import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Safe Firebase initialization wrapper.
///
/// To connect your live Firebase project:
/// 1. Run `dart pub global activate flutterfire_cli`
/// 2. Run `flutterfire configure` in the project root
/// 3. Pass `DefaultFirebaseOptions.currentPlatform` to [FirebaseBootstrap.initialize].
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _isConfigured = false;
  static String? _lastError;

  static bool get isConfigured => _isConfigured || Firebase.apps.isNotEmpty;
  static String? get lastError => _lastError;

  static Future<bool> initialize({FirebaseOptions? options}) async {
    if (Firebase.apps.isNotEmpty) {
      _isConfigured = true;
      return true;
    }
    try {
      if (options != null) {
        await Firebase.initializeApp(options: options);
      } else if (!kIsWeb) {
        // On Android/iOS, native google-services.json / GoogleService-Info.plist
        // allows Firebase.initializeApp() with no explicit options.
        await Firebase.initializeApp();
      } else {
        // On Web without flutterfire_options, skip throwing and allow
        // graceful setup notice + offline-ready mode.
        _lastError =
            'Firebase Web options not configured. Run `flutterfire configure` to enable live Firebase Auth & Firestore.';
        _isConfigured = false;
        return false;
      }
      _isConfigured = Firebase.apps.isNotEmpty;
      return _isConfigured;
    } catch (e) {
      _lastError = e.toString();
      _isConfigured = false;
      return false;
    }
  }
}
