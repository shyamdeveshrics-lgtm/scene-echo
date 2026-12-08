/// Core constants and enumerations used across SceneEcho.
class AppConstants {
  AppConstants._();

  static const String appName = 'SceneEcho';
  static const String tagline = 'Some scenes end. Their lessons stay.';
  static const String taglineTamil =
      'சில காட்சிகள் முடிந்தாலும், அவற்றின் பாடங்கள் நிலைத்திருக்கும்.';

  // SharedPreferences keys
  static const String prefThemeMode = 'scene_echo_theme_mode';
  static const String prefLanguage = 'scene_echo_language';
  static const String prefNotificationsEnabled = 'scene_echo_notif_enabled';
  static const String prefNotificationHour = 'scene_echo_notif_hour';
  static const String prefNotificationMinute = 'scene_echo_notif_minute';
  static const String prefLocalUid = 'scene_echo_local_uid';
  static const String prefLastViewedDate = 'scene_echo_last_viewed_date';

  // Hive box names
  static const String boxMovies = 'movies_box';
  static const String boxCharacters = 'characters_box';
  static const String boxQuotes = 'quotes_box';
  static const String boxSchedule = 'schedule_box';
  static const String boxUser = 'user_box';
  static const String boxFavorites = 'favorites_box';
  static const String boxHistory = 'history_box';
  static const String boxPendingSync = 'pending_sync_box';

  // Asset data paths
  static const String moviesAssetPath = 'assets/data/movies.json';
  static const String charactersAssetPath = 'assets/data/characters.json';
  static const String quotesAssetPath = 'assets/data/quotes.json';
  static const String scheduleAssetPath = 'assets/data/daily_schedule.json';

  // Support / legal links (documented placeholders for store deployment)
  static const String privacyPolicyUrl = 'https://sceneecho.app/privacy';
  static const String termsUrl = 'https://sceneecho.app/terms';
}

enum CollectionType {
  animatedMovies('animated_movies', 'Animated Movies', 'அனிமேஷன் திரைப்படங்கள்'),
  tamilCinema('tamil_cinema', 'Tamil Cinema', 'தமிழ் சினிமா'),
  hollywood('hollywood', 'Hollywood', 'ஹாலிவுட்'),
  cartoons('cartoons', 'Cartoons', 'கார்ட்டூன் தொடர்கள்'),
  anime('anime', 'Anime', 'அனிமே');

  const CollectionType(this.id, this.displayName, this.tamilName);
  final String id;
  final String displayName;
  final String tamilName;

  static CollectionType fromId(String id) {
    return CollectionType.values.firstWhere(
      (c) => c.id == id,
      orElse: () => CollectionType.animatedMovies,
    );
  }
}

enum QuoteType {
  actualDialogue('actual_dialogue', 'Verified Dialogue', 'அசல் வசனம்'),
  translatedDialogue(
    'translated_dialogue',
    'Translated Dialogue',
    'மொழிபெயர்க்கப்பட்ட வசனம்',
  ),
  originalInspired(
    'original_inspired',
    'Character-Inspired Lesson',
    'கதாபாத்திர ஊக்கச் சிந்தனை',
  ),
  originalQuote('original_quote', 'Original Quote', 'சீன்எக்கோ அசல் சிந்தனை');

  const QuoteType(this.id, this.displayName, this.tamilLabel);
  final String id;
  final String displayName;
  final String tamilLabel;

  static QuoteType fromId(String id) {
    return QuoteType.values.firstWhere(
      (t) => t.id == id,
      orElse: () => QuoteType.originalInspired,
    );
  }
}

enum AppLanguage {
  english('en', 'English', 'English'),
  tamil('ta', 'Tamil', 'தமிழ்'),
  bilingual('bi', 'Bilingual (EN + TA)', 'இருமொழி (EN + தமிழ்)');

  const AppLanguage(this.code, this.displayName, this.nativeLabel);
  final String code;
  final String displayName;
  final String nativeLabel;

  static AppLanguage fromCode(String code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.english,
    );
  }
}

enum AppThemePreference {
  system('system', 'System Default'),
  light('light', 'Warm Cream (Light)'),
  dark('dark', 'Cinematic Dark');

  const AppThemePreference(this.id, this.label);
  final String id;
  final String label;

  static AppThemePreference fromId(String id) {
    return AppThemePreference.values.firstWhere(
      (t) => t.id == id,
      orElse: () => AppThemePreference.system,
    );
  }
}

class QuoteCategories {
  QuoteCategories._();

  static const List<String> all = [
    'Motivation',
    'Friendship',
    'Love',
    'Success',
    'Life',
    'Happiness',
    'Courage',
    'Confidence',
    'Failure',
    'Dreams',
    'Family',
    'Leadership',
    'Wisdom',
    'Personal Growth',
    'Discipline',
  ];
}
