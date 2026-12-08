import '../../app/constants/app_constants.dart';
import '../../core/utilities/date_utils.dart';
import '../datasources/firestore_datasource.dart';
import '../local/hive_local_datasource.dart';
import '../models/favorite_record.dart';
import '../models/quote_model.dart';
import '../models/user_profile.dart';

/// Repository managing user profile, preferred name, daily streaks,
/// recently viewed history, and offline-first user-scoped favorites sync.
class UserRepository {
  UserRepository({
    required HiveLocalDataSource localDataSource,
    required RemoteDataSource remoteDataSource,
  }) : _local = localDataSource,
       _remote = remoteDataSource;

  final HiveLocalDataSource _local;
  final RemoteDataSource _remote;

  Future<UserProfile> loadOrCreateProfile({
    required String uid,
    required String email,
    String? displayName,
    String? photoUrl,
  }) async {
    UserProfile? profile;
    if (_remote.isConfigured) {
      try {
        profile = await _remote.fetchUserProfile(uid);
      } catch (_) {}
    }
    profile ??= _local.getUserProfile(uid);

    if (profile == null) {
      final now = DateTime.now();
      profile = UserProfile(
        uid: uid,
        preferredName: '',
        email: email,
        photoUrl: photoUrl,
        onboardingCompleted: false,
        streakDates: [SceneDateUtils.toDateKey(now)],
        createdAt: now,
        updatedAt: now,
      );
      await saveProfile(profile);
    } else {
      await _local.saveUserProfile(profile);
    }
    return profile;
  }

  Future<UserProfile> saveProfile(UserProfile profile) async {
    final updated = profile.copyWith(updatedAt: DateTime.now());
    await _local.saveUserProfile(updated);
    if (_remote.isConfigured) {
      try {
        await _remote.upsertUserProfile(updated);
      } catch (_) {
        await _local.enqueuePendingSync(
          updated.uid,
          'upsert_profile',
          updated.toMap(),
        );
      }
    }
    return updated;
  }

  Future<UserProfile> completeOnboarding(
    UserProfile profile,
    String preferredName,
  ) async {
    return saveProfile(
      profile.copyWith(
        preferredName: preferredName.trim(),
        onboardingCompleted: true,
      ),
    );
  }

  Future<UserProfile> recordDailyVisit(
    UserProfile profile,
    DateTime date,
  ) async {
    final key = SceneDateUtils.toDateKey(date);
    if (profile.streakDates.contains(key)) return profile;
    final nextDates = [...profile.streakDates, key];
    return saveProfile(profile.copyWith(streakDates: nextDates));
  }

  Future<UserProfile> recordQuoteViewed(
    UserProfile profile,
    String quoteId, {
    String? movieId,
  }) async {
    final viewed = profile.viewedQuoteIds.contains(quoteId)
        ? profile.viewedQuoteIds
        : [...profile.viewedQuoteIds, quoteId];

    final recentQuotes = [
      quoteId,
      ...profile.recentlyViewedQuoteIds.where((id) => id != quoteId),
    ].take(15).toList();

    final recentMovies = movieId == null
        ? profile.recentlyViewedMovieIds
        : [
            movieId,
            ...profile.recentlyViewedMovieIds.where((id) => id != movieId),
          ].take(15).toList();

    return saveProfile(
      profile.copyWith(
        viewedQuoteIds: viewed,
        recentlyViewedQuoteIds: recentQuotes,
        recentlyViewedMovieIds: recentMovies,
      ),
    );
  }

  Future<List<FavoriteRecord>> loadFavorites(String uid) async {
    final localFavs = _local.getFavorites(uid);
    if (_remote.isConfigured) {
      try {
        await flushPendingSyncs(uid);
        final remoteFavs = await _remote.fetchFavorites(uid);
        if (remoteFavs.isNotEmpty || localFavs.isEmpty) {
          await _local.replaceFavorites(uid, remoteFavs);
          return remoteFavs;
        }
      } catch (_) {}
    }
    return localFavs;
  }

  Future<List<FavoriteRecord>> toggleFavorite(
    String uid,
    QuoteModel quote,
  ) async {
    final current = _local.getFavorites(uid);
    final exists = current.any((f) => f.quoteId == quote.id);
    if (exists) {
      await _local.removeFavorite(uid, quote.id);
      if (_remote.isConfigured) {
        try {
          await _remote.removeFavorite(uid, quote.id);
        } catch (_) {
          await _local.enqueuePendingSync(uid, 'remove_favorite', {
            'favoriteId': quote.id,
          });
        }
      }
    } else {
      final record = FavoriteRecord(
        favoriteId: quote.id,
        quoteId: quote.id,
        movieId: quote.movieId,
        characterId: quote.characterId,
        category: quote.category,
        savedAt: DateTime.now(),
      );
      await _local.saveFavorite(uid, record);
      if (_remote.isConfigured) {
        try {
          await _remote.addFavorite(uid, record);
        } catch (_) {
          await _local.enqueuePendingSync(
            uid,
            'add_favorite',
            record.toMap(),
          );
        }
      }
    }
    return _local.getFavorites(uid);
  }

  Future<void> flushPendingSyncs(String uid) async {
    if (!_remote.isConfigured) return;
    final pending = _local.getPendingSyncs(uid);
    for (final item in pending) {
      final id = item['id'] as String;
      final action = item['action'] as String;
      final payload = Map<String, dynamic>.from(item['payload'] as Map);
      try {
        switch (action) {
          case 'upsert_profile':
            await _remote.upsertUserProfile(UserProfile.fromMap(payload));
            break;
          case 'add_favorite':
            await _remote.addFavorite(uid, FavoriteRecord.fromMap(payload));
            break;
          case 'remove_favorite':
            await _remote.removeFavorite(
              uid,
              (payload['favoriteId'] ?? '').toString(),
            );
            break;
        }
        await _local.removePendingSync(id);
      } catch (_) {
        // Keep in queue for next connectivity restore
      }
    }
  }

  Future<void> deleteAllUserData(String uid) async {
    await _local.deleteUserProfile(uid);
    await _local.clearFavoritesForUser(uid);
    await _local.clearPendingSyncsForUser(uid);
    if (_remote.isConfigured) {
      await _remote.deleteUserData(uid);
    }
  }
}

/// Helper extension for checking language preferences cleanly.
extension UserLanguageX on UserProfile {
  bool get isTamilPrimary => preferredLanguage == AppLanguage.tamil;
  bool get isBilingual => preferredLanguage == AppLanguage.bilingual;
}
