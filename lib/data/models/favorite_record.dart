/// User-scoped favorite record stored in `users/{uid}/favorites/{favoriteId}`
/// and cached locally in Hive for offline access and deferred sync.
class FavoriteRecord {
  const FavoriteRecord({
    required this.favoriteId,
    required this.quoteId,
    this.movieId,
    this.characterId,
    required this.category,
    required this.savedAt,
  });

  final String favoriteId;
  final String quoteId;
  final String? movieId;
  final String? characterId;
  final String category;
  final DateTime savedAt;

  Map<String, dynamic> toMap() {
    return {
      'favoriteId': favoriteId,
      'quoteId': quoteId,
      'movieId': movieId,
      'characterId': characterId,
      'category': category,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory FavoriteRecord.fromMap(Map<String, dynamic> map) {
    return FavoriteRecord(
      favoriteId: (map['favoriteId'] ?? map['quoteId'] ?? '').toString(),
      quoteId: (map['quoteId'] ?? '').toString(),
      movieId: map['movieId']?.toString(),
      characterId: map['characterId']?.toString(),
      category: (map['category'] ?? 'Wisdom').toString(),
      savedAt:
          DateTime.tryParse((map['savedAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
