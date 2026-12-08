import 'dart:math';
import '../../core/utilities/date_utils.dart';
import '../datasources/bundled_content_datasource.dart';
import '../datasources/firestore_datasource.dart';
import '../local/hive_local_datasource.dart';
import '../models/character_model.dart';
import '../models/daily_schedule_entry.dart';
import '../models/movie_model.dart';
import '../models/quote_model.dart';

/// Single source of truth for SceneEcho's content library and 365/366-day Quote Engine.
class ContentRepository {
  ContentRepository({
    required BundledContentDataSource bundledDataSource,
    required HiveLocalDataSource localDataSource,
    required RemoteDataSource remoteDataSource,
  }) : _bundled = bundledDataSource,
       _local = localDataSource,
       _remote = remoteDataSource;

  final BundledContentDataSource _bundled;
  final HiveLocalDataSource _local;
  final RemoteDataSource _remote;

  final Map<String, MovieModel> _moviesById = {};
  final Map<String, CharacterModel> _charactersById = {};
  final Map<String, QuoteModel> _quotesById = {};
  final Map<String, DailyScheduleEntry> _scheduleByKey = {};

  bool _loaded = false;
  bool get isLoaded => _loaded;

  List<MovieModel> get allMovies => _moviesById.values.toList(growable: false);
  List<CharacterModel> get allCharacters =>
      _charactersById.values.toList(growable: false);
  List<QuoteModel> get allQuotes => _quotesById.values.toList(growable: false);
  List<DailyScheduleEntry> get allScheduleEntries =>
      _scheduleByKey.values.toList(growable: false);

  /// Initializes the content library from Hive cache -> Bundled JSON -> Remote Firestore sync.
  Future<void> initialize({bool syncRemote = true}) async {
    if (!_loaded) {
      final cachedMovies = _local.getCachedMovies();
      final cachedChars = _local.getCachedCharacters();
      final cachedQuotes = _local.getCachedQuotes();
      final cachedSchedule = _local.getCachedSchedule();

      if (cachedMovies.isNotEmpty &&
          cachedChars.isNotEmpty &&
          cachedQuotes.isNotEmpty &&
          cachedSchedule.isNotEmpty) {
        _indexAll(
          movies: cachedMovies,
          characters: cachedChars,
          quotes: cachedQuotes,
          schedule: cachedSchedule,
        );
      } else {
        final results = await Future.wait([
          _bundled.loadMovies(),
          _bundled.loadCharacters(),
          _bundled.loadQuotes(),
          _bundled.loadSchedule(),
        ]);
        final movies = results[0] as List<MovieModel>;
        final chars = results[1] as List<CharacterModel>;
        final quotes = results[2] as List<QuoteModel>;
        final schedule = results[3] as List<DailyScheduleEntry>;

        _indexAll(
          movies: movies,
          characters: chars,
          quotes: quotes,
          schedule: schedule,
        );

        await Future.wait([
          _local.cacheMovies(movies),
          _local.cacheCharacters(chars),
          _local.cacheQuotes(quotes),
          _local.cacheSchedule(schedule),
        ]);
      }
      _loaded = true;
    }

    if (syncRemote && _remote.isConfigured) {
      await syncFromRemote();
    }
  }

  /// Imports additional structured JSON content without modifying application code.
  Future<void> importScheduleOverrides(List<DailyScheduleEntry> entries) async {
    for (final entry in entries) {
      if (entry.published) {
        _scheduleByKey[entry.date] = entry;
      }
    }
    await _local.cacheSchedule(_scheduleByKey.values.toList());
  }

  Future<void> syncFromRemote() async {
    if (!_remote.isConfigured) return;
    try {
      final remoteMovies = await _remote.fetchMovies();
      if (remoteMovies.isNotEmpty) {
        for (final m in remoteMovies) {
          _moviesById[m.id] = m;
        }
        await _local.cacheMovies(allMovies);
      }

      final remoteChars = await _remote.fetchCharacters();
      if (remoteChars.isNotEmpty) {
        for (final c in remoteChars) {
          _charactersById[c.id] = c;
        }
        await _local.cacheCharacters(allCharacters);
      }

      final remoteQuotes = await _remote.fetchQuotes();
      if (remoteQuotes.isNotEmpty) {
        for (final q in remoteQuotes) {
          _quotesById[q.id] = q;
        }
        await _local.cacheQuotes(allQuotes);
      }

      final remoteSchedule = await _remote.fetchDailyScheduleOverrides();
      if (remoteSchedule.isNotEmpty) {
        await importScheduleOverrides(remoteSchedule);
      }
    } catch (_) {
      // Gracefully keep cached offline data when remote sync fails.
    }
  }

  void _indexAll({
    required List<MovieModel> movies,
    required List<CharacterModel> characters,
    required List<QuoteModel> quotes,
    required List<DailyScheduleEntry> schedule,
  }) {
    _moviesById
      ..clear()
      ..addEntries(movies.map((m) => MapEntry(m.id, m)));
    _charactersById
      ..clear()
      ..addEntries(characters.map((c) => MapEntry(c.id, c)));
    _quotesById
      ..clear()
      ..addEntries(quotes.map((q) => MapEntry(q.id, q)));
    _scheduleByKey
      ..clear()
      ..addEntries(schedule.map((s) => MapEntry(s.date, s)));
  }

  MovieModel? getMovieById(String? id) => id == null ? null : _moviesById[id];
  CharacterModel? getCharacterById(String? id) =>
      id == null ? null : _charactersById[id];
  QuoteModel? getQuoteById(String? id) => id == null ? null : _quotesById[id];

  /// Deterministic 365/366-Day Quote Engine:
  /// 1. Checks exact `YYYY-MM-DD` override (e.g. from Firestore remote updates).
  /// 2. Falls back to annual `MM-DD` schedule (supporting `02-29` leap years).
  /// 3. Guarantees identical quote for all users on the same calendar date.
  DailyScheduleEntry? getScheduleEntryForDate(DateTime date) {
    final exactKey = SceneDateUtils.toDateKey(date);
    final exact = _scheduleByKey[exactKey];
    if (exact != null && exact.published) return exact;

    final monthDayKey = SceneDateUtils.toMonthDayKey(date);
    final annual = _scheduleByKey[monthDayKey];
    if (annual != null && annual.published) return annual;

    if (_quotesById.isEmpty) return null;
    // Deterministic fallback if schedule entry is missing
    final quotes = allQuotes;
    final idx = (SceneDateUtils.dayOfYear(date) - 1) % quotes.length;
    final fallbackQuote = quotes[idx];
    return DailyScheduleEntry(
      date: exactKey,
      quoteId: fallbackQuote.id,
      movieId: fallbackQuote.movieId,
      characterId: fallbackQuote.characterId,
      category: fallbackQuote.category,
      themeTitle: fallbackQuote.category,
      published: true,
    );
  }

  QuoteModel? getOfficialDailyQuote(DateTime date) {
    final entry = getScheduleEntryForDate(date);
    if (entry == null) return null;
    return _quotesById[entry.quoteId] ??
        (allQuotes.isNotEmpty ? allQuotes.first : null);
  }

  /// Deterministic Movie of the Day paired with a different title from Quote of the Day
  /// when possible, so users discover two distinct cinematic works every day.
  MovieModel? getMovieOfTheDay(DateTime date) {
    if (_moviesById.isEmpty) return null;
    final dailyQuote = getOfficialDailyQuote(date);
    final movies = allMovies;
    final seed = date.year * 1000 + SceneDateUtils.dayOfYear(date);
    var idx = seed % movies.length;
    if (movies.length > 1 && movies[idx].id == dailyQuote?.movieId) {
      idx = (idx + 1) % movies.length;
    }
    return movies[idx];
  }

  /// Deterministic daily Character Spotlight distinct from Quote of the Day character.
  CharacterModel? getCharacterSpotlight(DateTime date) {
    if (_charactersById.isEmpty) return null;
    final dailyQuote = getOfficialDailyQuote(date);
    final chars = allCharacters;
    final seed = date.year * 500 + SceneDateUtils.dayOfYear(date) * 7;
    var idx = seed % chars.length;
    if (chars.length > 1 && chars[idx].id == dailyQuote?.characterId) {
      idx = (idx + 1) % chars.length;
    }
    return chars[idx];
  }

  /// Separate random discovery quote that never alters the official Quote of the Day.
  QuoteModel? getRandomDiscoveryQuote({String? excludeQuoteId, Random? random}) {
    if (_quotesById.isEmpty) return null;
    final rng = random ?? Random();
    final quotes = allQuotes;
    if (quotes.length == 1) return quotes.first;
    QuoteModel candidate;
    var attempts = 0;
    do {
      candidate = quotes[rng.nextInt(quotes.length)];
      attempts++;
    } while (candidate.id == excludeQuoteId && attempts < 10);
    return candidate;
  }

  List<MovieModel> moviesByCollection(String collectionId) {
    return allMovies
        .where((m) => m.belongsToCollection(collectionId))
        .toList(growable: false);
  }

  List<CharacterModel> charactersForMovie(String movieId) {
    return allCharacters
        .where((c) => c.movieId == movieId)
        .toList(growable: false);
  }

  List<QuoteModel> quotesForMovie(String movieId) {
    return allQuotes
        .where((q) => q.movieId == movieId)
        .toList(growable: false);
  }

  List<QuoteModel> quotesForCharacter(String characterId) {
    return allQuotes
        .where((q) => q.characterId == characterId)
        .toList(growable: false);
  }

  List<QuoteModel> relatedQuotes(QuoteModel quote, {int limit = 6}) {
    return allQuotes
        .where(
          (q) =>
              q.id != quote.id &&
              (q.movieId == quote.movieId ||
                  q.characterId == quote.characterId ||
                  q.category == quote.category),
        )
        .take(limit)
        .toList(growable: false);
  }

  List<MovieModel> relatedMovies(MovieModel movie, {int limit = 6}) {
    return allMovies
        .where(
          (m) =>
              m.id != movie.id &&
              m.collections.any((c) => movie.collections.contains(c)),
        )
        .take(limit)
        .toList(growable: false);
  }

  /// Global search across movies, characters, and quotes with partial case-insensitive matching.
  SearchResults search({
    String query = '',
    String? collectionId,
    String? category,
    String? languageFilter,
  }) {
    final q = query.trim().toLowerCase();

    bool matchesLanguage(String itemLang) {
      if (languageFilter == null || languageFilter.isEmpty) return true;
      return itemLang.toLowerCase() == languageFilter.toLowerCase();
    }

    final matchingMovies = allMovies.where((m) {
      if (collectionId != null && !m.belongsToCollection(collectionId)) {
        return false;
      }
      if (!matchesLanguage(m.language)) return false;
      if (q.isEmpty) return true;
      return m.title.toLowerCase().contains(q) ||
          m.description.toLowerCase().contains(q) ||
          m.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();

    final matchingCharacters = allCharacters.where((c) {
      final movie = getMovieById(c.movieId);
      if (collectionId != null &&
          (movie == null || !movie.belongsToCollection(collectionId))) {
        return false;
      }
      if (!matchesLanguage(c.language)) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q) ||
          (movie?.title.toLowerCase().contains(q) ?? false);
    }).toList();

    final matchingQuotes = allQuotes.where((quote) {
      final movie = getMovieById(quote.movieId);
      final char = getCharacterById(quote.characterId);
      if (collectionId != null &&
          (movie == null || !movie.belongsToCollection(collectionId))) {
        return false;
      }
      if (category != null &&
          category.isNotEmpty &&
          quote.category.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (!matchesLanguage(quote.language)) return false;
      if (q.isEmpty) return true;
      return quote.text.toLowerCase().contains(q) ||
          (quote.textTa?.toLowerCase().contains(q) ?? false) ||
          quote.category.toLowerCase().contains(q) ||
          quote.lifeLesson.toLowerCase().contains(q) ||
          (movie?.title.toLowerCase().contains(q) ?? false) ||
          (char?.name.toLowerCase().contains(q) ?? false);
    }).toList();

    return SearchResults(
      movies: matchingMovies,
      characters: matchingCharacters,
      quotes: matchingQuotes,
    );
  }
}

class SearchResults {
  const SearchResults({
    required this.movies,
    required this.characters,
    required this.quotes,
  });

  final List<MovieModel> movies;
  final List<CharacterModel> characters;
  final List<QuoteModel> quotes;

  bool get isEmpty => movies.isEmpty && characters.isEmpty && quotes.isEmpty;
}
