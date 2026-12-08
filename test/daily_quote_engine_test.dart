import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:scene_echo/core/utilities/date_utils.dart';
import 'package:scene_echo/data/datasources/bundled_content_datasource.dart';
import 'package:scene_echo/data/datasources/firestore_datasource.dart';
import 'package:scene_echo/data/local/hive_local_datasource.dart';
import 'package:scene_echo/data/models/daily_schedule_entry.dart';
import 'package:scene_echo/data/repositories/content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late HiveLocalDataSource local;
  late ContentRepository repo;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('scene_echo_engine_test_');
    local = HiveLocalDataSource();
    await local.init(testPath: tempDir.path);
    repo = ContentRepository(
      bundledDataSource: const BundledContentDataSource(),
      localDataSource: local,
      remoteDataSource: FirestoreDataSource(),
    );
    await repo.initialize(syncRemote: false);
  });

  tearDownAll(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('Content library meets scale & integrity targets', () {
    expect(repo.allMovies.length, greaterThanOrEqualTo(250));
    expect(repo.allCharacters.length, greaterThanOrEqualTo(300));
    expect(repo.allQuotes.length, greaterThanOrEqualTo(500));
    expect(repo.allScheduleEntries.length, greaterThanOrEqualTo(366));

    // Verify no duplicate movie IDs
    final movieIds = repo.allMovies.map((m) => m.id).toSet();
    expect(movieIds.length, repo.allMovies.length);

    // Verify every character points to a valid movie
    for (final char in repo.allCharacters) {
      expect(
        repo.getMovieById(char.movieId),
        isNotNull,
        reason: 'Character ${char.name} has invalid movieId ${char.movieId}',
      );
    }

    // Verify every quote's characterId belongs to its movieId
    for (final quote in repo.allQuotes) {
      if (quote.characterId != null) {
        final char = repo.getCharacterById(quote.characterId);
        expect(char, isNotNull);
        expect(char!.movieId, quote.movieId);
      }
    }
  });

  test('366-day schedule has zero duplicates and no consecutive repeats', () {
    final start = DateTime(2024, 1, 1); // Leap year (366 days)
    final seenQuoteIds = <String>{};
    String? prevMovieId;
    String? prevCharId;

    for (var i = 0; i < 366; i++) {
      final d = start.add(Duration(days: i));
      final quote = repo.getOfficialDailyQuote(d);
      expect(quote, isNotNull);
      expect(
        seenQuoteIds.add(quote!.id),
        isTrue,
        reason: 'Duplicate quote ${quote.id} on ${SceneDateUtils.toDateKey(d)}',
      );
      if (prevMovieId != null) {
        expect(quote.movieId, isNot(equals(prevMovieId)));
      }
      if (prevCharId != null && quote.characterId != null) {
        expect(quote.characterId, isNot(equals(prevCharId)));
      }
      prevMovieId = quote.movieId;
      prevCharId = quote.characterId;
    }
  });

  test('Daily quote is deterministic for same date and handles leap year', () {
    final leapDay = DateTime(2024, 2, 29);
    final q1 = repo.getOfficialDailyQuote(leapDay);
    final q2 = repo.getOfficialDailyQuote(DateTime(2024, 2, 29, 23, 59));
    expect(q1?.id, equals(q2?.id));

    // March 1 is consistent across leap and non-leap years
    final mar1Leap = repo.getOfficialDailyQuote(DateTime(2024, 3, 1));
    final mar1NonLeap = repo.getOfficialDailyQuote(DateTime(2025, 3, 1));
    expect(mar1Leap?.id, equals(mar1NonLeap?.id));
    expect(mar1Leap?.id, isNot(equals(q1?.id)));
  });

  test('Random discovery quote does not alter official daily quote', () {
    final today = DateTime(2026, 6, 15);
    final officialBefore = repo.getOfficialDailyQuote(today);
    final random = repo.getRandomDiscoveryQuote(
      excludeQuoteId: officialBefore?.id,
    );
    final officialAfter = repo.getOfficialDailyQuote(today);

    expect(random, isNotNull);
    expect(random!.id, isNot(equals(officialBefore?.id)));
    expect(officialAfter?.id, equals(officialBefore?.id));
  });

  test('Schedule can be updated remotely without modifying app code', () async {
    final targetDate = DateTime(2026, 12, 25);
    final customQuote = repo.allQuotes.last;
    await repo.importScheduleOverrides([
      DailyScheduleEntry(
        date: '2026-12-25',
        quoteId: customQuote.id,
        movieId: customQuote.movieId,
        characterId: customQuote.characterId,
        category: customQuote.category,
        published: true,
      ),
    ]);
    expect(repo.getOfficialDailyQuote(targetDate)?.id, equals(customQuote.id));
  });
}
