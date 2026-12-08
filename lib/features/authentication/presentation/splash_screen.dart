import 'package:flutter/material.dart';
import '../../../app/constants/app_constants.dart';
import '../../../core/widgets/scene_echo_logo.dart';

/// Cinematic splash screen shown while SceneEcho initializes Hive,
/// content library, and Firebase Auth session state.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SceneEchoLogo(
                size: 92,
                showWordmark: true,
                showTagline: true,
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Preparing ${AppConstants.appName}...',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
