import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/scene_echo_logo.dart';

/// Welcome & Authentication screen supporting Google, Apple, and Email/Password,
/// with clear setup guidance and offline preview when Firebase isn't configured yet.
class WelcomeAuthScreen extends ConsumerStatefulWidget {
  const WelcomeAuthScreen({super.key});

  @override
  ConsumerState<WelcomeAuthScreen> createState() => _WelcomeAuthScreenState();
}

class _WelcomeAuthScreenState extends ConsumerState<WelcomeAuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isRegister = false;
  bool _showEmailForm = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final authService = ref.watch(authServiceProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  const Center(
                    child: SceneEchoLogo(
                      size: 82,
                      showWordmark: true,
                      showTagline: true,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.colorScheme.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Welcome to ${AppConstants.appName}',
                          style: theme.textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Discover daily wisdom, character lessons, and unforgettable reflections across animated films, Tamil cinema, Hollywood, cartoons, and anime.',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 22),
                        if (session.errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.error.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              session.errorMessage!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark
                                    ? const Color(0xFFFFB4B4)
                                    : AppColors.error,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        ElevatedButton.icon(
                          onPressed: session.isBusy
                              ? null
                              : () => ref
                                    .read(appSessionProvider.notifier)
                                    .signInWithGoogle(),
                          icon: const Icon(Icons.g_mobiledata_rounded, size: 26),
                          label: const Text('Continue with Google'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: session.isBusy
                              ? null
                              : () => ref
                                    .read(appSessionProvider.notifier)
                                    .signInWithApple(),
                          icon: const Icon(Icons.apple_rounded, size: 22),
                          label: const Text('Continue with Apple'),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            setState(() => _showEmailForm = !_showEmailForm);
                          },
                          child: Text(
                            _showEmailForm
                                ? 'Hide Email Sign-In'
                                : 'Use Email & Password',
                          ),
                        ),
                        if (_showEmailForm) ...[
                          const Divider(height: 24),
                          Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    labelText: 'Email address',
                                    prefixIcon: Icon(Icons.mail_outline_rounded),
                                  ),
                                  validator: (v) {
                                    if (v == null || !v.contains('@')) {
                                      return 'Enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(Icons.lock_outline_rounded),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.length < 6) {
                                      return 'At least 6 characters';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton(
                                  onPressed: session.isBusy
                                      ? null
                                      : () {
                                          if (_formKey.currentState
                                                  ?.validate() ??
                                              false) {
                                            final notifier = ref.read(
                                              appSessionProvider.notifier,
                                            );
                                            if (_isRegister) {
                                              notifier.registerWithEmail(
                                                _emailController.text,
                                                _passwordController.text,
                                              );
                                            } else {
                                              notifier.signInWithEmail(
                                                _emailController.text,
                                                _passwordController.text,
                                              );
                                            }
                                          }
                                        },
                                  child: Text(
                                    _isRegister ? 'Create Account' : 'Sign In',
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    setState(() => _isRegister = !_isRegister);
                                  },
                                  child: Text(
                                    _isRegister
                                        ? 'Already have an account? Sign in'
                                        : 'New to SceneEcho? Create an account',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!authService.isFirebaseReady) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer.withValues(
                          alpha: 0.55,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.mutedGold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: AppColors.mutedGold,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Local Offline Preview Available',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: 14.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Firebase credentials are not attached yet (run `flutterfire configure` for live Google/Apple/Firestore sync). You can explore the full SceneEcho experience locally right now.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: session.isBusy
                                ? null
                                : () => ref
                                      .read(appSessionProvider.notifier)
                                      .enterOfflinePreviewMode(),
                            icon: const Icon(Icons.offline_bolt_rounded),
                            label: const Text('Continue in Offline Preview'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (session.isBusy) ...[
                    const SizedBox(height: 18),
                    const Center(child: CircularProgressIndicator()),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
