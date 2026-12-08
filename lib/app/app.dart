import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'constants/app_constants.dart';
import 'providers.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class SceneEchoApp extends ConsumerStatefulWidget {
  const SceneEchoApp({super.key, this.skipBootstrap = false});

  final bool skipBootstrap;

  @override
  ConsumerState<SceneEchoApp> createState() => _SceneEchoAppState();
}

class _SceneEchoAppState extends ConsumerState<SceneEchoApp> {
  @override
  void initState() {
    super.initState();
    if (!widget.skipBootstrap) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(appSessionProvider.notifier).bootstrap(
          onNotificationTap: (payload) {
            if (payload != null && payload.startsWith('quo_')) {
              ref.read(goRouterProvider).push('/quote/$payload');
            } else {
              ref.read(goRouterProvider).go('/home');
            }
          },
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: session.themeMode,
      routerConfig: router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ta'),
      ],
    );
  }
}
