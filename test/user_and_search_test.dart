import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:scene_echo/app/constants/app_constants.dart';
import 'package:scene_echo/core/services/notification_service.dart';
import 'package:scene_echo/core/utilities/date_utils.dart';
import 'package:scene_echo/data/datasources/bundled_content_datasource.dart';
import 'package:scene_echo/data/datasources/firestore_datasource.dart';
import 'package:scene_echo/data/local/hive_local_datasource.dart';
import 'package:scene_echo/data/repositories/content_repository.dart';
import 'package:scene_echo/data/repositories/user_repository.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late HiveLocalDataSource local;
  late ContentRepository contentRepo;
  late UserRepository userRepo;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('scene_echo_user_test_');
    local = HiveLocalDataSource();
    await local.init(testPath: tempDir.path);
    final remote = FirestoreDataSource();
    contentRepo = ContentRepository(
      bundledDataSource: const BundledContentDataSource(),
      localDataSource: local,
      remoteDataSource: remote,
    );
    await contentRepo.initialize(syncRemote: false);
    userRepo = UserRepository(
      localDataSource: local,
      remoteDataSource: remote,
    );
  });

  tearDownAll(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('Personalized greetings cover morning, afternoon, evening, night', () {
    expect(
      SceneDateUtils.personalizedGreeting(DateTime(2026, 1, 1, 8), 'Ananya'),
      'Good morning, Ananya!',
    );
    expect(
      SceneDateUtils.personalizedGreeting(DateTime(2026, 1, 1, 14), 'Ananya'),
      'Good afternoon, Ananya!',
    );
    expect(
      SceneDateUtils.personalizedGreeting(DateTime(2026, 1, 1, 19), 'Ananya'),
      'Good evening, Ananya!',
    );
    expect(
      SceneDateUtils.personalizedGreeting(DateTime(2026, 1, 1, 23), 'Ananya'),
      'Good night, Ananya!',
    );
    expect(
      SceneDateUtils.personalizedGreeting(
        DateTime(2026, 1, 1, 8),
        'கவிதா',
        tamil: true,
      ),
      'காலை வணக்கம், கவிதா!',
    );
  });

  test('Daily streak calculates consecutive days accurately', () {
    final ref = DateTime(2026, 5, 10);
    final streak = SceneDateUtils.calculateDailyStreak([
      '2026-05-08',
      '2026-05-09',
      '2026-05-10',
    ], referenceDate: ref);
    expect(streak, 3);
  });

  test('Onboarding preferred name and favorites persist per user offline', () async {
    var profile = await userRepo.loadOrCreateProfile(
      uid: 'user_a',
      email: 'a@example.com',
    );
    expect(profile.onboardingCompleted, isFalse);

    profile = await userRepo.completeOnboarding(profile, 'Karthik');
    expect(profile.onboardingCompleted, isTrue);
    expect(profile.preferredName, 'Karthik');

    final reloaded = await userRepo.loadOrCreateProfile(
      uid: 'user_a',
      email: 'a@example.com',
    );
    expect(reloaded.preferredName, 'Karthik');
    expect(reloaded.onboardingCompleted, isTrue);

    final quote = contentRepo.allQuotes.first;
    await userRepo.toggleFavorite('user_a', quote);
    expect((await userRepo.loadFavorites('user_a')).length, 1);
    // User B cannot see User A's favorites
    expect((await userRepo.loadFavorites('user_b')).length, 0);

    await userRepo.toggleFavorite('user_a', quote);
    expect((await userRepo.loadFavorites('user_a')).length, 0);
  });

  test('Global search supports partial matching, collection & language filters', () {
    final poResults = contentRepo.search(query: 'kung fu');
    expect(poResults.movies.any((m) => m.title == 'Kung Fu Panda'), isTrue);

    final tamilResults = contentRepo.search(
      query: 'soorarai',
      collectionId: CollectionType.tamilCinema.id,
      languageFilter: 'Bilingual',
    );
    expect(
      tamilResults.movies.any((m) => m.title == 'Soorarai Pottru'),
      isTrue,
    );
  });

  test('Notification nextInstanceOfTime schedules future occurrence', () {
    tz.initializeTimeZones();
    final now = tz.TZDateTime(tz.local, 2026, 5, 10, 9, 30);
    final nextSameDay = NotificationService.nextInstanceOfTime(
      hour: 10,
      minute: 0,
      nowOverride: now,
    );
    expect(nextSameDay.day, 10);

    final nextTomorrow = NotificationService.nextInstanceOfTime(
      hour: 8,
      minute: 0,
      nowOverride: now,
    );
    expect(nextTomorrow.day, 11);
  });
}
