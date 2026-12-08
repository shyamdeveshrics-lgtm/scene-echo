import '../../app/constants/app_constants.dart';

/// Persistent user profile stored in Firestore (`users/{uid}`) and Hive.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.preferredName,
    required this.email,
    this.photoUrl,
    this.preferredLanguage = AppLanguage.english,
    this.theme = AppThemePreference.system,
    this.notificationEnabled = true,
    this.notificationTime = '08:00',
    this.onboardingCompleted = false,
    this.streakDates = const [],
    this.viewedQuoteIds = const [],
    this.recentlyViewedQuoteIds = const [],
    this.recentlyViewedMovieIds = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String preferredName;
  final String email;
  final String? photoUrl;
  final AppLanguage preferredLanguage;
  final AppThemePreference theme;
  final bool notificationEnabled;
  final String notificationTime;
  final bool onboardingCompleted;
  final List<String> streakDates;
  final List<String> viewedQuoteIds;
  final List<String> recentlyViewedQuoteIds;
  final List<String> recentlyViewedMovieIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile copyWith({
    String? uid,
    String? preferredName,
    String? email,
    String? photoUrl,
    AppLanguage? preferredLanguage,
    AppThemePreference? theme,
    bool? notificationEnabled,
    String? notificationTime,
    bool? onboardingCompleted,
    List<String>? streakDates,
    List<String>? viewedQuoteIds,
    List<String>? recentlyViewedQuoteIds,
    List<String>? recentlyViewedMovieIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      preferredName: preferredName ?? this.preferredName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      theme: theme ?? this.theme,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      notificationTime: notificationTime ?? this.notificationTime,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      streakDates: streakDates ?? this.streakDates,
      viewedQuoteIds: viewedQuoteIds ?? this.viewedQuoteIds,
      recentlyViewedQuoteIds:
          recentlyViewedQuoteIds ?? this.recentlyViewedQuoteIds,
      recentlyViewedMovieIds:
          recentlyViewedMovieIds ?? this.recentlyViewedMovieIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'preferredName': preferredName,
      'email': email,
      'photoUrl': photoUrl,
      'preferredLanguage': preferredLanguage.code,
      'theme': theme.id,
      'notificationEnabled': notificationEnabled,
      'notificationTime': notificationTime,
      'onboardingCompleted': onboardingCompleted,
      'streakDates': streakDates,
      'viewedQuoteIds': viewedQuoteIds,
      'recentlyViewedQuoteIds': recentlyViewedQuoteIds,
      'recentlyViewedMovieIds': recentlyViewedMovieIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic raw) {
      if (raw is DateTime) return raw;
      if (raw is String) {
        return DateTime.tryParse(raw) ?? DateTime.now();
      }
      // Support Firestore Timestamp without importing cloud_firestore in pure model
      try {
        final dynamic dt = (raw as dynamic)?.toDate();
        if (dt is DateTime) return dt;
      } catch (_) {}
      return DateTime.now();
    }

    return UserProfile(
      uid: (map['uid'] ?? '').toString(),
      preferredName: (map['preferredName'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      photoUrl: map['photoUrl']?.toString(),
      preferredLanguage: AppLanguage.fromCode(
        (map['preferredLanguage'] ?? 'en').toString(),
      ),
      theme: AppThemePreference.fromId((map['theme'] ?? 'system').toString()),
      notificationEnabled: map['notificationEnabled'] as bool? ?? true,
      notificationTime: (map['notificationTime'] ?? '08:00').toString(),
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
      streakDates: List<String>.from(map['streakDates'] as List? ?? const []),
      viewedQuoteIds: List<String>.from(
        map['viewedQuoteIds'] as List? ?? const [],
      ),
      recentlyViewedQuoteIds: List<String>.from(
        map['recentlyViewedQuoteIds'] as List? ?? const [],
      ),
      recentlyViewedMovieIds: List<String>.from(
        map['recentlyViewedMovieIds'] as List? ?? const [],
      ),
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }
}
