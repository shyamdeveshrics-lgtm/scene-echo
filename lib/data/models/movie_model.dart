/// Structured movie or series entry stored once and discoverable across collections.
class MovieModel {
  const MovieModel({
    required this.id,
    required this.title,
    required this.collection,
    required this.collections,
    required this.description,
    this.releaseYear,
    this.posterReference,
    required this.language,
    this.tags = const [],
    this.isSeries = false,
  });

  final String id;
  final String title;
  final String collection;
  final List<String> collections;
  final String description;
  final int? releaseYear;
  final String? posterReference;
  final String language;
  final List<String> tags;
  final bool isSeries;

  bool belongsToCollection(String collectionId) {
    return collection == collectionId || collections.contains(collectionId);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'collection': collection,
      'collections': collections,
      'description': description,
      'releaseYear': releaseYear,
      'posterReference': posterReference,
      'language': language,
      'tags': tags,
      'isSeries': isSeries,
    };
  }

  factory MovieModel.fromMap(Map<String, dynamic> map) {
    final primaryCollection = (map['collection'] ?? 'animated_movies')
        .toString();
    final cols = List<String>.from(map['collections'] as List? ?? const []);
    if (!cols.contains(primaryCollection)) {
      cols.insert(0, primaryCollection);
    }
    return MovieModel(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      collection: primaryCollection,
      collections: cols,
      description: (map['description'] ?? '').toString(),
      releaseYear: (map['releaseYear'] as num?)?.toInt(),
      posterReference: map['posterReference']?.toString(),
      language: (map['language'] ?? 'English').toString(),
      tags: List<String>.from(map['tags'] as List? ?? const []),
      isSeries: map['isSeries'] as bool? ?? false,
    );
  }
}
