import 'dart:convert';
import 'package:flutter/services.dart';
import '../../app/constants/app_constants.dart';
import '../models/character_model.dart';
import '../models/daily_schedule_entry.dart';
import '../models/movie_model.dart';
import '../models/quote_model.dart';

/// Loads curated bundled datasets from `assets/data/*.json` and supports
/// structured external JSON content import without code modifications.
class BundledContentDataSource {
  const BundledContentDataSource({AssetBundle? assetBundle})
    : _bundle = assetBundle;

  final AssetBundle? _bundle;

  AssetBundle get _effectiveBundle => _bundle ?? rootBundle;

  Future<List<MovieModel>> loadMovies() async {
    final raw = await _effectiveBundle.loadString(AppConstants.moviesAssetPath);
    return parseMoviesJson(raw);
  }

  Future<List<CharacterModel>> loadCharacters() async {
    final raw = await _effectiveBundle.loadString(
      AppConstants.charactersAssetPath,
    );
    return parseCharactersJson(raw);
  }

  Future<List<QuoteModel>> loadQuotes() async {
    final raw = await _effectiveBundle.loadString(AppConstants.quotesAssetPath);
    return parseQuotesJson(raw);
  }

  Future<List<DailyScheduleEntry>> loadSchedule() async {
    final raw = await _effectiveBundle.loadString(
      AppConstants.scheduleAssetPath,
    );
    return parseScheduleJson(raw);
  }

  static List<MovieModel> parseMoviesJson(String jsonString) {
    final list = jsonDecode(jsonString) as List<dynamic>;
    return list
        .map((e) => MovieModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  static List<CharacterModel> parseCharactersJson(String jsonString) {
    final list = jsonDecode(jsonString) as List<dynamic>;
    return list
        .map((e) => CharacterModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  static List<QuoteModel> parseQuotesJson(String jsonString) {
    final list = jsonDecode(jsonString) as List<dynamic>;
    return list
        .map((e) => QuoteModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  static List<DailyScheduleEntry> parseScheduleJson(String jsonString) {
    final list = jsonDecode(jsonString) as List<dynamic>;
    return list
        .map((e) => DailyScheduleEntry.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}
