import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:scene_echo/app/app.dart';
import 'package:scene_echo/app/providers.dart';
import 'package:scene_echo/core/services/connectivity_service.dart';
import 'package:scene_echo/data/datasources/bundled_content_datasource.dart';
import 'package:scene_echo/data/datasources/firestore_datasource.dart';
import 'package:scene_echo/data/local/hive_local_datasource.dart';
import 'package:scene_echo/data/repositories/content_repository.dart';
import 'package:scene_echo/data/repositories/user_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeConnectivityService extends ConnectivityService {
  @override
  Future<bool> isOnline() async => true;

  @override
  Stream<bool> onlineChanges() => Stream<bool>.value(true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  late Directory tempDir;
  late HiveLocalDataSource local;
  late ContentRepository contentRepo;
  late UserRepository userRepo;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('scene_echo_widget_test_');
    local = HiveLocalDataSource();
    await local.init(testPath: tempDir.path);
    final remote = FirestoreDataSource();
    contentRepo = ContentRepository(
      bundledDataSource: const BundledContentDataSource(),
      localDataSource: local,
      remoteDataSource: remote,
    );
    await contentRepo.initialize(syncRemote: false);
    userRepo = UserRepository(localDataSource: local, remoteDataSource: remote);
  });

  tearDownAll(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets('Full user flow: Welcome -> Offline Preview -> Onboarding -> Home & Navigation', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hiveLocalDataSourceProvider.overrideWithValue(local),
          contentRepositoryProvider.overrideWithValue(contentRepo),
          userRepositoryProvider.overrideWithValue(userRepo),
          connectivityServiceProvider.overrideWithValue(
            _FakeConnectivityService(),
          ),
        ],
        child: const SceneEchoApp(),
      ),
    );

    // Let post-frame bootstrap complete
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Welcome & Auth screen should show real Google & Apple buttons + Offline Preview
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
    expect(find.text('Continue in Offline Preview'), findsOneWidget);

    // Scroll to & tap Offline Preview
    final offlineBtn = find.text('Continue in Offline Preview');
    await tester.ensureVisible(offlineBtn);
    await tester.pump();
    await tester.tap(offlineBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Onboarding screen asks "What should we call you?"
    expect(find.text('What should we call you?'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Vikram');
    await tester.tap(find.text('Begin My Daily Journey'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Home Screen shows personalized greeting & Quote of the Day & Bottom Navigation
    expect(find.textContaining('Vikram!'), findsOneWidget);
    expect(find.text('QUOTE OF THE DAY'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Navigate to Explore
    await tester.tap(find.text('Explore'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Character Explorer'), findsOneWidget);

    // Navigate to Profile
    await tester.tap(find.text('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Profile & Settings'), findsOneWidget);

    // Cleanly unmount before tearDownAll closes Hive
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
