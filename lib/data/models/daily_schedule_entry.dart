/// Deterministic daily schedule entry (`daily_schedule/{date}`).
class DailyScheduleEntry {
  const DailyScheduleEntry({
    required this.date,
    required this.quoteId,
    this.movieId,
    this.characterId,
    required this.category,
    this.themeTitle = '',
    this.published = true,
  });

  /// `MM-DD` for annual template or `YYYY-MM-DD` for remote Firestore overrides.
  final String date;
  final String quoteId;
  final String? movieId;
  final String? characterId;
  final String category;
  final String themeTitle;
  final bool published;

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'quoteId': quoteId,
      'movieId': movieId,
      'characterId': characterId,
      'category': category,
      'themeTitle': themeTitle,
      'published': published,
    };
  }

  factory DailyScheduleEntry.fromMap(Map<String, dynamic> map) {
    return DailyScheduleEntry(
      date: (map['date'] ?? '').toString(),
      quoteId: (map['quoteId'] ?? '').toString(),
      movieId: map['movieId']?.toString(),
      characterId: map['characterId']?.toString(),
      category: (map['category'] ?? 'Inspiration').toString(),
      themeTitle: (map['themeTitle'] ?? '').toString(),
      published: map['published'] as bool? ?? true,
    );
  }
}
