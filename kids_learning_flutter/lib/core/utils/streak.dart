/// Pure date helpers and streak rules (no clock access, easy to test).
class StreakLogic {
  const StreakLogic._();

  static String dayKey(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  static DateTime? parseDay(String? key) {
    if (key == null || key.isEmpty) return null;
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// Whole calendar days from [from] to [to] (DST safe).
  static int daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  /// New streak value after the child is active on [today].
  /// Same day keeps it, the next day extends it, a gap restarts at 1.
  static int onActivity({
    required String? lastActiveDay,
    required int currentStreak,
    required DateTime today,
  }) {
    final last = parseDay(lastActiveDay);
    if (last == null) return 1;
    final gap = daysBetween(last, today);
    if (gap <= 0) return currentStreak < 1 ? 1 : currentStreak;
    if (gap == 1) return currentStreak + 1;
    return 1;
  }

  /// Streak to display today: it stays alive until a whole day is missed.
  static int displayStreak({
    required String? lastActiveDay,
    required int storedStreak,
    required DateTime today,
  }) {
    final last = parseDay(lastActiveDay);
    if (last == null) return 0;
    final gap = daysBetween(last, today);
    return gap <= 1 ? storedStreak : 0;
  }
}
