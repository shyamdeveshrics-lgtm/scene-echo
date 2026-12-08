import '../../app/constants/app_constants.dart';

/// Inspirational quote record with transparent attribution type,
/// explanation, life lesson, and optional Tamil translation/original text.
class QuoteModel {
  const QuoteModel({
    required this.id,
    required this.text,
    this.textTa,
    this.movieId,
    this.characterId,
    required this.category,
    required this.language,
    required this.quoteType,
    required this.explanation,
    required this.lifeLesson,
    this.explanationTa,
    this.lifeLessonTa,
    this.imageReference,
    required this.createdAt,
  });

  final String id;
  final String text;
  final String? textTa;
  final String? movieId;
  final String? characterId;
  final String category;
  final String language;
  final QuoteType quoteType;
  final String explanation;
  final String lifeLesson;
  final String? explanationTa;
  final String? lifeLessonTa;
  final String? imageReference;
  final DateTime createdAt;

  bool get isOriginalQuote =>
      quoteType == QuoteType.originalQuote || characterId == null;

  String displayText(AppLanguage pref) {
    if (pref == AppLanguage.tamil && textTa != null && textTa!.trim().isNotEmpty) {
      return textTa!;
    }
    return text;
  }

  String displayExplanation(AppLanguage pref) {
    if (pref == AppLanguage.tamil &&
        explanationTa != null &&
        explanationTa!.trim().isNotEmpty) {
      return explanationTa!;
    }
    return explanation;
  }

  String displayLifeLesson(AppLanguage pref) {
    if (pref == AppLanguage.tamil &&
        lifeLessonTa != null &&
        lifeLessonTa!.trim().isNotEmpty) {
      return lifeLessonTa!;
    }
    return lifeLesson;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'textTa': textTa,
      'movieId': movieId,
      'characterId': characterId,
      'category': category,
      'language': language,
      'quoteType': quoteType.id,
      'explanation': explanation,
      'lifeLesson': lifeLesson,
      'explanationTa': explanationTa,
      'lifeLessonTa': lifeLessonTa,
      'imageReference': imageReference,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory QuoteModel.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic raw) {
      if (raw is DateTime) return raw;
      if (raw is String) {
        return DateTime.tryParse(raw) ?? DateTime(2026, 1, 1);
      }
      return DateTime(2026, 1, 1);
    }

    return QuoteModel(
      id: (map['id'] ?? '').toString(),
      text: (map['text'] ?? '').toString(),
      textTa: map['textTa']?.toString(),
      movieId: map['movieId']?.toString(),
      characterId: map['characterId']?.toString(),
      category: (map['category'] ?? 'Wisdom').toString(),
      language: (map['language'] ?? 'English').toString(),
      quoteType: QuoteType.fromId((map['quoteType'] ?? 'original_inspired').toString()),
      explanation: (map['explanation'] ?? '').toString(),
      lifeLesson: (map['lifeLesson'] ?? '').toString(),
      explanationTa: map['explanationTa']?.toString(),
      lifeLessonTa: map['lifeLessonTa']?.toString(),
      imageReference: map['imageReference']?.toString(),
      createdAt: parseDate(map['createdAt']),
    );
  }
}
