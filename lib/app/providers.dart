import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/errors/app_exception.dart';
import '../core/services/auth_service.dart';
import '../core/services/connectivity_service.dart';
import '../core/services/firebase_bootstrap.dart';
import '../core/services/notification_service.dart';
import '../data/datasources/bundled_content_datasource.dart';
import '../data/datasources/firestore_datasource.dart';
import '../data/local/hive_local_datasource.dart';
import '../data/models/favorite_record.dart';
import '../data/models/quote_model.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/user_repository.dart';
import 'constants/app_constants.dart';

// --- Core Infrastructure Providers ---

final hiveLocalDataSourceProvider = Provider<HiveLocalDataSource>(
  (ref) => HiveLocalDataSource(),
);

final bundledContentDataSourceProvider = Provider<BundledContentDataSource>(
  (ref) => const BundledContentDataSource(),
);

final remoteDataSourceProvider = Provider<RemoteDataSource>(
  (ref) => FirestoreDataSource(),
);

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => ContentRepository(
    bundledDataSource: ref.watch(bundledContentDataSourceProvider),
    localDataSource: ref.watch(hiveLocalDataSourceProvider),
    remoteDataSource: ref.watch(remoteDataSourceProvider),
  ),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(
    localDataSource: ref.watch(hiveLocalDataSourceProvider),
    remoteDataSource: ref.watch(remoteDataSourceProvider),
  ),
);

final authServiceProvider = Provider<AuthService>(
  (ref) => FirebaseAuthService(),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(),
);

final isOnlineProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.onlineChanges();
});

// --- Application Session State ---

enum AuthStatus { initializing, unauthenticated, needsOnboarding, authenticated }

class AppSessionState {
  const AppSessionState({
    this.status = AuthStatus.initializing,
    this.sessionUser,
    this.profile,
    this.favorites = const [],
    this.isOfflinePreview = false,
    this.isBusy = false,
    this.errorMessage,
    this.themePreference = AppThemePreference.system,
    this.languagePreference = AppLanguage.english,
    this.notificationsEnabled = true,
    this.notificationTime = const TimeOfDay(hour: 8, minute: 0),
  });

  final AuthStatus status;
  final AuthSessionUser? sessionUser;
  final UserProfile? profile;
  final List<FavoriteRecord> favorites;
  final bool isOfflinePreview;
  final bool isBusy;
  final String? errorMessage;
  final AppThemePreference themePreference;
  final AppLanguage languagePreference;
  final bool notificationsEnabled;
  final TimeOfDay notificationTime;

  ThemeMode get themeMode => switch (themePreference) {
    AppThemePreference.light => ThemeMode.light,
    AppThemePreference.dark => ThemeMode.dark,
    AppThemePreference.system => ThemeMode.system,
  };

  bool isFavorite(String quoteId) =>
      favorites.any((f) => f.quoteId == quoteId);

  AppSessionState copyWith({
    AuthStatus? status,
    AuthSessionUser? sessionUser,
    bool clearSessionUser = false,
    UserProfile? profile,
    bool clearProfile = false,
    List<FavoriteRecord>? favorites,
    bool? isOfflinePreview,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
    AppThemePreference? themePreference,
    AppLanguage? languagePreference,
    bool? notificationsEnabled,
    TimeOfDay? notificationTime,
  }) {
    return AppSessionState(
      status: status ?? this.status,
      sessionUser: clearSessionUser ? null : (sessionUser ?? this.sessionUser),
      profile: clearProfile ? null : (profile ?? this.profile),
      favorites: favorites ?? this.favorites,
      isOfflinePreview: isOfflinePreview ?? this.isOfflinePreview,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      themePreference: themePreference ?? this.themePreference,
      languagePreference: languagePreference ?? this.languagePreference,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationTime: notificationTime ?? this.notificationTime,
    );
  }
}

final appSessionProvider =
    NotifierProvider<AppSessionController, AppSessionState>(
      AppSessionController.new,
    );

class AppSessionController extends Notifier<AppSessionState> {
  StreamSubscription<AuthSessionUser?>? _authSub;
  StreamSubscription<bool>? _connSub;

  @override
  AppSessionState build() {
    ref.onDispose(() {
      _authSub?.cancel();
      _connSub?.cancel();
    });
    return const AppSessionState();
  }

  Future<void> bootstrap({void Function(String? payload)? onNotificationTap}) async {
    final local = ref.read(hiveLocalDataSourceProvider);
    final contentRepo = ref.read(contentRepositoryProvider);
    final authService = ref.read(authServiceProvider);
    final notifService = ref.read(notificationServiceProvider);
    final connService = ref.read(connectivityServiceProvider);

    await local.init();
    await contentRepo.initialize(syncRemote: FirebaseBootstrap.isConfigured);
    await notifService.initialize(onTap: onNotificationTap);

    // Load local settings
    final prefs = await SharedPreferences.getInstance();
    final themePref = AppThemePreference.fromId(
      prefs.getString(AppConstants.prefThemeMode) ?? 'system',
    );
    final langPref = AppLanguage.fromCode(
      prefs.getString(AppConstants.prefLanguage) ?? 'en',
    );
    final notifEnabled =
        prefs.getBool(AppConstants.prefNotificationsEnabled) ?? true;
    final notifHour = prefs.getInt(AppConstants.prefNotificationHour) ?? 8;
    final notifMin = prefs.getInt(AppConstants.prefNotificationMinute) ?? 0;

    state = state.copyWith(
      themePreference: themePref,
      languagePreference: langPref,
      notificationsEnabled: notifEnabled,
      notificationTime: TimeOfDay(hour: notifHour, minute: notifMin),
    );

    // Listen for connectivity restoration to flush pending offline syncs
    _connSub?.cancel();
    _connSub = connService.onlineChanges().listen((online) {
      if (online && state.sessionUser != null) {
        ref.read(userRepositoryProvider).flushPendingSyncs(state.sessionUser!.uid);
        contentRepo.syncFromRemote();
      }
    });

    // Check existing Firebase session or saved local offline-preview UID
    final currentFirebaseUser = authService.currentUser;
    if (currentFirebaseUser != null) {
      await _activateUserSession(currentFirebaseUser);
    } else {
      final localPreviewUid = prefs.getString(AppConstants.prefLocalUid);
      if (localPreviewUid != null && !authService.isFirebaseReady) {
        final previewUser = AuthSessionUser(
          uid: localPreviewUid,
          email: 'offline@sceneecho.app',
          providerId: 'local_preview',
        );
        await _activateUserSession(previewUser, isOfflinePreview: true);
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    }

    if (authService.isFirebaseReady) {
      _authSub?.cancel();
      _authSub = authService.authStateChanges().listen((user) async {
        if (user == null) {
          if (!state.isOfflinePreview &&
              state.status != AuthStatus.initializing) {
            state = state.copyWith(
              status: AuthStatus.unauthenticated,
              clearSessionUser: true,
              clearProfile: true,
              favorites: const [],
            );
          }
        } else if (state.sessionUser?.uid != user.uid) {
          await _activateUserSession(user);
        }
      });
    }
  }

  Future<void> _activateUserSession(
    AuthSessionUser user, {
    bool isOfflinePreview = false,
  }) async {
    final userRepo = ref.read(userRepositoryProvider);
    var profile = await userRepo.loadOrCreateProfile(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
    );
    profile = await userRepo.recordDailyVisit(profile, DateTime.now());
    final favorites = await userRepo.loadFavorites(user.uid);

    state = state.copyWith(
      status: profile.onboardingCompleted
          ? AuthStatus.authenticated
          : AuthStatus.needsOnboarding,
      sessionUser: user,
      profile: profile,
      favorites: favorites,
      isOfflinePreview: isOfflinePreview,
      themePreference: profile.theme,
      languagePreference: profile.preferredLanguage,
      notificationsEnabled: profile.notificationEnabled,
      clearError: true,
    );

    if (state.notificationsEnabled) {
      final dailyQuote = ref
          .read(contentRepositoryProvider)
          .getOfficialDailyQuote(DateTime.now());
      await ref.read(notificationServiceProvider).scheduleDailyReminder(
        hour: state.notificationTime.hour,
        minute: state.notificationTime.minute,
        previewQuote: dailyQuote,
      );
    }
  }

  Future<void> signInWithGoogle() async {
    await _runAuthAction(() async {
      final user = await ref.read(authServiceProvider).signInWithGoogle();
      await _activateUserSession(user);
    });
  }

  Future<void> signInWithApple() async {
    await _runAuthAction(() async {
      final user = await ref.read(authServiceProvider).signInWithApple();
      await _activateUserSession(user);
    });
  }

  Future<void> signInWithEmail(String email, String password) async {
    await _runAuthAction(() async {
      final user = await ref
          .read(authServiceProvider)
          .signInWithEmail(email: email, password: password);
      await _activateUserSession(user);
    });
  }

  Future<void> registerWithEmail(String email, String password) async {
    await _runAuthAction(() async {
      final user = await ref
          .read(authServiceProvider)
          .registerWithEmail(email: email, password: password);
      await _activateUserSession(user);
    });
  }

  /// Explicit local-only preview mode when Firebase project credentials are not yet attached.
  Future<void> enterOfflinePreviewMode() async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      const previewUid = 'local_preview_user';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.prefLocalUid, previewUid);
      const user = AuthSessionUser(
        uid: previewUid,
        email: 'offline@sceneecho.app',
        providerId: 'local_preview',
      );
      await _activateUserSession(user, isOfflinePreview: true);
    } finally {
      state = state.copyWith(isBusy: false);
    }
  }

  Future<void> _runAuthAction(Future<void> Function() action) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      await action();
    } on AppException catch (e) {
      state = state.copyWith(errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    } finally {
      state = state.copyWith(isBusy: false);
    }
  }

  Future<void> completeOnboarding(String preferredName) async {
    final profile = state.profile;
    if (profile == null) return;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final updated = await ref
          .read(userRepositoryProvider)
          .completeOnboarding(profile, preferredName);
      state = state.copyWith(
        profile: updated,
        status: AuthStatus.authenticated,
      );
    } finally {
      state = state.copyWith(isBusy: false);
    }
  }

  Future<void> updatePreferredName(String newName) async {
    final profile = state.profile;
    if (profile == null) return;
    final updated = await ref
        .read(userRepositoryProvider)
        .saveProfile(profile.copyWith(preferredName: newName.trim()));
    state = state.copyWith(profile: updated);
  }

  Future<void> updateThemePreference(AppThemePreference pref) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefThemeMode, pref.id);
    state = state.copyWith(themePreference: pref);

    final profile = state.profile;
    if (profile != null) {
      final updated = await ref
          .read(userRepositoryProvider)
          .saveProfile(profile.copyWith(theme: pref));
      state = state.copyWith(profile: updated);
    }
  }

  Future<void> updateLanguagePreference(AppLanguage lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefLanguage, lang.code);
    state = state.copyWith(languagePreference: lang);

    final profile = state.profile;
    if (profile != null) {
      final updated = await ref
          .read(userRepositoryProvider)
          .saveProfile(profile.copyWith(preferredLanguage: lang));
      state = state.copyWith(profile: updated);
    }
  }

  Future<void> updateNotificationSettings({
    required bool enabled,
    required TimeOfDay time,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefNotificationsEnabled, enabled);
    await prefs.setInt(AppConstants.prefNotificationHour, time.hour);
    await prefs.setInt(AppConstants.prefNotificationMinute, time.minute);

    final notifService = ref.read(notificationServiceProvider);
    if (enabled) {
      await notifService.requestPermission();
      final dailyQuote = ref
          .read(contentRepositoryProvider)
          .getOfficialDailyQuote(DateTime.now());
      await notifService.scheduleDailyReminder(
        hour: time.hour,
        minute: time.minute,
        previewQuote: dailyQuote,
      );
    } else {
      await notifService.cancelDailyReminder();
    }

    state = state.copyWith(
      notificationsEnabled: enabled,
      notificationTime: time,
    );

    final profile = state.profile;
    if (profile != null) {
      final formatted =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      final updated = await ref.read(userRepositoryProvider).saveProfile(
        profile.copyWith(
          notificationEnabled: enabled,
          notificationTime: formatted,
        ),
      );
      state = state.copyWith(profile: updated);
    }
  }

  Future<void> toggleFavorite(QuoteModel quote) async {
    final uid = state.sessionUser?.uid;
    if (uid == null) return;
    final updated = await ref
        .read(userRepositoryProvider)
        .toggleFavorite(uid, quote);
    state = state.copyWith(favorites: updated);
  }

  Future<void> recordQuoteViewed(QuoteModel quote) async {
    final profile = state.profile;
    if (profile == null) return;
    final updated = await ref.read(userRepositoryProvider).recordQuoteViewed(
      profile,
      quote.id,
      movieId: quote.movieId,
    );
    state = state.copyWith(profile: updated);
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefLocalUid);
    await ref.read(authServiceProvider).signOut();
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      clearSessionUser: true,
      clearProfile: true,
      favorites: const [],
      isOfflinePreview: false,
      clearError: true,
    );
  }

  Future<void> deleteAccount() async {
    final uid = state.sessionUser?.uid;
    if (uid == null) return;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      await ref.read(userRepositoryProvider).deleteAllUserData(uid);
      if (!state.isOfflinePreview &&
          ref.read(authServiceProvider).isFirebaseReady) {
        await ref.read(authServiceProvider).deleteAccount();
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.prefLocalUid);
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        clearSessionUser: true,
        clearProfile: true,
        favorites: const [],
        isOfflinePreview: false,
      );
    } on AppException catch (e) {
      state = state.copyWith(errorMessage: e.message);
    } finally {
      state = state.copyWith(isBusy: false);
    }
  }
}
