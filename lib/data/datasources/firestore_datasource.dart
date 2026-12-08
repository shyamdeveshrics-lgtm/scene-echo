import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/character_model.dart';
import '../models/daily_schedule_entry.dart';
import '../models/favorite_record.dart';
import '../models/movie_model.dart';
import '../models/quote_model.dart';
import '../models/user_profile.dart';

/// Abstraction for remote Firestore operations so tests and offline mode
/// can run cleanly without requiring live Firebase credentials.
abstract class RemoteDataSource {
  bool get isConfigured;

  Future<UserProfile?> fetchUserProfile(String uid);
  Future<void> upsertUserProfile(UserProfile profile);
  Future<void> deleteUserData(String uid);

  Future<List<FavoriteRecord>> fetchFavorites(String uid);
  Future<void> addFavorite(String uid, FavoriteRecord record);
  Future<void> removeFavorite(String uid, String favoriteId);

  Future<List<MovieModel>> fetchMovies();
  Future<List<CharacterModel>> fetchCharacters();
  Future<List<QuoteModel>> fetchQuotes();
  Future<List<DailyScheduleEntry>> fetchDailyScheduleOverrides();
}

/// Production Cloud Firestore implementation.
class FirestoreDataSource implements RemoteDataSource {
  FirestoreDataSource({FirebaseFirestore? db}) : _firestore = db;

  final FirebaseFirestore? _firestore;

  @override
  bool get isConfigured => _firestore != null || Firebase.apps.isNotEmpty;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  @override
  Future<UserProfile?> fetchUserProfile(String uid) async {
    if (!isConfigured) return null;
    final snap = await _db.collection('users').doc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return UserProfile.fromMap(snap.data()!);
  }

  @override
  Future<void> upsertUserProfile(UserProfile profile) async {
    if (!isConfigured) return;
    await _db
        .collection('users')
        .doc(profile.uid)
        .set(profile.toMap(), SetOptions(merge: true));
  }

  @override
  Future<void> deleteUserData(String uid) async {
    if (!isConfigured) return;
    final favsSnap = await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .get();
    final batch = _db.batch();
    for (final doc in favsSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_db.collection('users').doc(uid));
    await batch.commit();
  }

  @override
  Future<List<FavoriteRecord>> fetchFavorites(String uid) async {
    if (!isConfigured) return const [];
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .orderBy('savedAt', descending: true)
        .get();
    return snap.docs.map((d) => FavoriteRecord.fromMap(d.data())).toList();
  }

  @override
  Future<void> addFavorite(String uid, FavoriteRecord record) async {
    if (!isConfigured) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(record.favoriteId)
        .set(record.toMap(), SetOptions(merge: true));
  }

  @override
  Future<void> removeFavorite(String uid, String favoriteId) async {
    if (!isConfigured) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(favoriteId)
        .delete();
  }

  @override
  Future<List<MovieModel>> fetchMovies() async {
    if (!isConfigured) return const [];
    final snap = await _db.collection('movies').get();
    return snap.docs.map((d) {
      final data = Map<String, dynamic>.from(d.data());
      data['id'] ??= d.id;
      return MovieModel.fromMap(data);
    }).toList();
  }

  @override
  Future<List<CharacterModel>> fetchCharacters() async {
    if (!isConfigured) return const [];
    final snap = await _db.collection('characters').get();
    return snap.docs.map((d) {
      final data = Map<String, dynamic>.from(d.data());
      data['id'] ??= d.id;
      return CharacterModel.fromMap(data);
    }).toList();
  }

  @override
  Future<List<QuoteModel>> fetchQuotes() async {
    if (!isConfigured) return const [];
    final snap = await _db.collection('quotes').get();
    return snap.docs.map((d) {
      final data = Map<String, dynamic>.from(d.data());
      data['id'] ??= d.id;
      return QuoteModel.fromMap(data);
    }).toList();
  }

  @override
  Future<List<DailyScheduleEntry>> fetchDailyScheduleOverrides() async {
    if (!isConfigured) return const [];
    final snap = await _db
        .collection('daily_schedule')
        .where('published', isEqualTo: true)
        .get();
    return snap.docs.map((d) {
      final data = Map<String, dynamic>.from(d.data());
      data['date'] ??= d.id;
      return DailyScheduleEntry.fromMap(data);
    }).toList();
  }
}
