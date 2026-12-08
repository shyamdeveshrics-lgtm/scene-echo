import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'app/app.dart';
import 'core/services/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  // Initializes Firebase when native config (google-services.json / GoogleService-Info.plist)
  // or DefaultFirebaseOptions is present; otherwise gracefully runs in offline-ready mode.
  await FirebaseBootstrap.initialize();

  runApp(
    const ProviderScope(
      child: SceneEchoApp(),
    ),
  );
}
