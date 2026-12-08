import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../app/constants/app_constants.dart';
import '../models/character_model.dart';
import '../models/daily_schedule_entry.dart';
import '../models/favorite_record.dart';
import '../models/movie_model.dart';
import '../models/quote_model.dart';
import '../models/user_profile.dart';

/// Hive-backed local cache for full offline support across all SceneEcho data.
class HiveLocalDataSource {
  HiveLocalDataSource({HiveInterface? hive}) : _hive = hive ?? Hive;

  final HiveInterface _hive;
  bool _initialized = false;

  Future<void> init({String? testPath}) async {
    if (_initialized) return;
    if (testPath != null) {
      _hive.init(testPath);
    } else if (!kIsWeb) {
      await _hive.initFlutter();
    } else {
      await _hive.initFlutter();
    }
    await Future.wait([
      _hive.openBox<String>(AppConstants.boxMovies),
      _hive.openBox<String>(AppConstants.boxCharacters),
      _hive.openBox<String>(AppConstants.boxQuotes),
      _hive.openBox<String>(AppConstants.boxSchedule),
      _hive.openBox<String>(AppConstants.boxUser),
      _hive.openBox<String>(AppConstants.boxFavorites),
      _hive.openBox<String>(AppConstants.boxHistory),
      _hive.openBox<String>(AppConstants.boxPendingSync),
    ]);
    _initialized = true;
  }

  Box<String> _box(String name) => _hive.box<String>(name);

  // --- Content Library Caching ---

  Future<void> cacheMovies(List<MovieModel> movies) async {
    final box = _box(AppConstants.boxMovies);
    final entries = <String, String>{
      for (final m in movies) m.id: jsonEncode(m.toMap()),
    };
    await box.putAll(entries);
  }

  List<MovieModel> getCachedMovies() {
    final box = _box(AppConstants.boxMovies);
    return box.values
        .map((raw) => MovieModel.fromMap(jsonDecode(raw) as Map<String, dynamic>))
        .toList();
  }

  Future<void> cacheCharacters(List<CharacterModel> characters) async {
    final box = _box(AppConstants.boxCharacters);
    final entries = <String, String>{
      for (final c in characters) c.id: jsonEncode(c.toMap()),
    };
    await box.putAll(entries);
  }

  List<CharacterModel> getCachedCharacters() {
    final box = _box(AppConstants.boxCharacters);
    return box.values
        .map(
          (raw) =>
              CharacterModel.fromMap(jsonDecode(raw) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> cacheQuotes(List<QuoteModel> quotes) async {
    final box = _box(AppConstants.boxQuotes);
    final entries = <String, String>{
      for (final q in quotes) q.id: jsonEncode(q.toMap()),
    };
    await box.putAll(entries);
  }

  List<QuoteModel> getCachedQuotes() {
    final box = _box(AppConstants.boxQuotes);
    return box.values
        .map((raw) => QuoteModel.fromMap(jsonDecode(raw) as Map<String, dynamic>))
        .toList();
  }

  Future<void> cacheSchedule(List<DailyScheduleEntry> entries) async {
    final box = _box(AppConstants.boxSchedule);
    final map = <String, String>{
      for (final e in entries) e.date: jsonEncode(e.toMap()),
    };
    await box.putAll(map);
  }

  List<DailyScheduleEntry> getCachedSchedule() {
    final box = _box(AppConstants.boxSchedule);
    return box.values
        .map(
          (raw) => DailyScheduleEntry.fromMap(
            jsonDecode(raw) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  // --- User Profile Caching ---

  Future<void> saveUserProfile(UserProfile profile) async {
    await _box(AppConstants.boxUser)
        .put(profile.uid, jsonEncode(profile.toMap()));
  }

  UserProfile? getUserProfile(String uid) {
    final raw = _box(AppConstants.boxUser).get(uid);
    if (raw == null) return null;
    return UserProfile.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> deleteUserProfile(String uid) async {
    await _box(AppConstants.boxUser).delete(uid);
  }

  // --- User-Scoped Favorites Caching ---

  String _favKey(String uid, String quoteId) => '$uid::$quoteId';

  Future<void> saveFavorite(String uid, FavoriteRecord fav) async {
    await _box(AppConstants.boxFavorites)
        .put(_favKey(uid, fav.favoriteId), jsonEncode(fav.toMap()));
  }

  Future<void> removeFavorite(String uid, String quoteId) async {
    await _box(AppConstants.boxFavorites).delete(_favKey(uid, quoteId));
  }

  Future<void> replaceFavorites(String uid, List<FavoriteRecord> items) async {
    final box = _box(AppConstants.boxFavorites);
    final prefix = '$uid::';
    final keysToDelete = box.keys
        .whereType<String>()
        .where((k) => k.startsWith(prefix))
        .toList();
    await box.deleteAll(keysToDelete);
    await box.putAll({
      for (final item in items) _favKey(uid, item.favoriteId): jsonEncode(item.toMap()),
    });
  }

  List<FavoriteRecord> getFavorites(String uid) {
    final box = _box(AppConstants.boxFavorites);
    final prefix = '$uid::';
    final list = <FavoriteRecord>[];
    for (final key in box.keys.whereType<String>()) {
      if (key.startsWith(prefix)) {
        final raw = box.get(key);
        if (raw != null) {
          list.add(
            FavoriteRecord.fromMap(jsonDecode(raw) as Map<String, dynamic>),
          );
        }
      }
    }
    list.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return list;
  }

  Future<void> clearFavoritesForUser(String uid) async {
    await replaceFavorites(uid, const []);
  }

  // --- Offline Pending Sync Queue ---

  Future<void> enqueuePendingSync(
    String uid,
    String actionType,
    Map<String, dynamic> payload,
  ) async {
    final box = _box(AppConstants.boxPendingSync);
    final id = '${uid}_${DateTime.now().microsecondsSinceEpoch}';
    await box.put(
      id,
      jsonEncode({
        'id': id,
        'uid': uid,
        'action': actionType,
        'payload': payload,
      }),
    );
  }

  List<Map<String, dynamic>> getPendingSyncs(String uid) {
    final box = _box(AppConstants.boxPendingSync);
    final results = <Map<String, dynamic>>[];
    for (final key in box.keys.whereType<String>()) {
      final raw = box.get(key);
      if (raw == null) continue;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded['uid'] == uid) {
        results.add(decoded);
      }
    }
    return results;
  }

  Future<void> removePendingSync(String id) async {
    await _box(AppConstants.boxPendingSync).delete(id);
  }

  Future<void> clearPendingSyncsForUser(String uid) async {
    final box = _box(AppConstants.boxPendingSync);
    final keysToRemove = <String>[];
    for (final key in box.keys.whereType<String>()) {
      final raw = box.get(key);
      if (raw == null) continue;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded['uid'] == uid) {
        keysToRemove.add(key);
      }
    }
    await box.deleteAll(keysToRemove);
  }
}
