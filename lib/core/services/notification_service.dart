import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../data/models/quote_model.dart';

/// Manages daily local notification scheduling and tap deep-linking.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int dailyQuoteNotificationId = 1001;
  static const String channelId = 'scene_echo_daily_quote';
  static const String channelName = 'Daily SceneEcho Inspiration';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  void Function(String? payload)? _onTap;

  Future<void> initialize({void Function(String? payload)? onTap}) async {
    _onTap = onTap;
    if (_initialized || kIsWeb) {
      _initialized = true;
      return;
    }

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (response) {
          _onTap?.call(response.payload);
        },
      );
    } catch (_) {
      // Gracefully skip on unsupported or headless test platforms.
    }
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await androidImpl?.requestNotificationsPermission() ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosImpl = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return await iosImpl?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            true;
      }
    } catch (_) {}
    return true;
  }

  /// Schedules (or replaces) the single daily quote reminder to prevent duplicates.
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    QuoteModel? previewQuote,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await initialize(onTap: _onTap);

    try {
      // Always cancel existing daily reminder first to prevent duplicates
      await _plugin.cancel(id: dailyQuoteNotificationId);

      final scheduled = nextInstanceOfTime(hour: hour, minute: minute);
      final body = previewQuote != null
          ? '"${previewQuote.text}"'
          : 'Your daily cinematic lesson awaits on SceneEcho.';

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: 'Daily movie-inspired quote and life lesson.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      );

      await _plugin.zonedSchedule(
        id: dailyQuoteNotificationId,
        scheduledDate: scheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: 'SceneEcho • Quote of the Day',
        body: body,
        payload: previewQuote?.id ?? 'daily_quote',
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Gracefully skip on unsupported or headless test platforms.
    }
  }

  Future<void> cancelDailyReminder() async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(id: dailyQuoteNotificationId);
    } catch (_) {}
  }

  static tz.TZDateTime nextInstanceOfTime({
    required int hour,
    required int minute,
    tz.TZDateTime? nowOverride,
  }) {
    final now = nowOverride ?? tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
