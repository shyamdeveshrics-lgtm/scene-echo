/// Date, greeting, and streak helper utilities for SceneEcho.
class SceneDateUtils {
  SceneDateUtils._();

  /// Returns `YYYY-MM-DD` in local calendar time.
  static String toDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Returns `MM-DD` for deterministic leap-year-safe annual scheduling.
  static String toMonthDayKey(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$m-$d';
  }

  /// Parses a `YYYY-MM-DD` string into a local [DateTime].
  static DateTime? parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// Returns true if [year] is a Gregorian leap year.
  static bool isLeapYear(int year) {
    if (year % 400 == 0) return true;
    if (year % 100 == 0) return false;
    return year % 4 == 0;
  }

  /// Day-of-year (1..366) for any date.
  static int dayOfYear(DateTime date) {
    final firstDay = DateTime(date.year, 1, 1);
    return date.difference(firstDay).inDays + 1;
  }

  /// Personalized time-of-day greeting per SceneEcho specification.
  static String personalizedGreeting(
    DateTime now,
    String preferredName, {
    bool tamil = false,
  }) {
    final cleanName = preferredName.trim().isEmpty
        ? 'Friend'
        : preferredName.trim();
    final hour = now.hour;
    if (tamil) {
      if (hour >= 5 && hour < 12) return 'காலை வணக்கம், $cleanName!';
      if (hour >= 12 && hour < 17) return 'மதிய வணக்கம், $cleanName!';
      if (hour >= 17 && hour < 21) return 'மாலை வணக்கம், $cleanName!';
      return 'இனிய இரவு, $cleanName!';
    }
    if (hour >= 5 && hour < 12) return 'Good morning, $cleanName!';
    if (hour >= 12 && hour < 17) return 'Good afternoon, $cleanName!';
    if (hour >= 17 && hour < 21) return 'Good evening, $cleanName!';
    return 'Good night, $cleanName!';
  }

  /// Computes the current daily streak ending today or yesterday from sorted/unsorted `YYYY-MM-DD` keys.
  static int calculateDailyStreak(
    Iterable<String> visitedDateKeys, {
    DateTime? referenceDate,
  }) {
    final dates = visitedDateKeys
        .map(parseDateKey)
        .whereType<DateTime>()
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet();
    if (dates.isEmpty) return 0;

    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    DateTime cursor;
    if (dates.contains(today)) {
      cursor = today;
    } else if (dates.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    int streak = 0;
    while (dates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
