/// Verified fictional character profile linked to a specific movie or series.
class CharacterModel {
  const CharacterModel({
    required this.id,
    required this.name,
    required this.movieId,
    required this.description,
    this.imageReference,
    required this.language,
    this.relatedQuoteIds = const [],
  });

  final String id;
  final String name;
  final String movieId;
  final String description;
  final String? imageReference;
  final String language;
  final List<String> relatedQuoteIds;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'movieId': movieId,
      'description': description,
      'imageReference': imageReference,
      'language': language,
      'relatedQuoteIds': relatedQuoteIds,
    };
  }

  factory CharacterModel.fromMap(Map<String, dynamic> map) {
    return CharacterModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      movieId: (map['movieId'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      imageReference: map['imageReference']?.toString(),
      language: (map['language'] ?? 'English').toString(),
      relatedQuoteIds: List<String>.from(
        map['relatedQuoteIds'] as List? ?? const [],
      ),
    );
  }
}
