import 'package:flutter_test/flutter_test.dart';
import 'package:kids_learning/core/utils/streak.dart';

void main() {
  final today = DateTime(2026, 12, 12, 9, 30);

  test('dayKey zero-pads and parseDay round-trips', () {
    expect(StreakLogic.dayKey(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
    expect(StreakLogic.parseDay('2026-03-05'), DateTime(2026, 3, 5));
    expect(StreakLogic.parseDay('nonsense'), isNull);
    expect(StreakLogic.parseDay(null), isNull);
  });

  test('first ever activity starts a streak of 1', () {
    expect(
      StreakLogic.onActivity(lastActiveDay: null, currentStreak: 0, today: today),
      1,
    );
  });

  test('more activity on the same day keeps the streak', () {
    expect(
      StreakLogic.onActivity(
          lastActiveDay: '2026-12-12', currentStreak: 4, today: today),
      4,
    );
  });

  test('activity on the next day extends the streak', () {
    expect(
      StreakLogic.onActivity(
          lastActiveDay: '2026-12-11', currentStreak: 4, today: today),
      5,
    );
  });

  test('crossing a month and year boundary still counts as consecutive', () {
    expect(
      StreakLogic.onActivity(
        lastActiveDay: '2026-12-31',
        currentStreak: 9,
        today: DateTime(2027, 1, 1, 8),
      ),
      10,
    );
  });

  test('a missed day restarts the streak at 1', () {
    expect(
      StreakLogic.onActivity(
          lastActiveDay: '2026-12-10', currentStreak: 12, today: today),
      1,
    );
  });

  test('clock moving backwards does not break the stored streak', () {
    expect(
      StreakLogic.onActivity(
          lastActiveDay: '2026-12-13', currentStreak: 3, today: today),
      3,
    );
  });

  test('daysBetween ignores time of day', () {
    expect(
      StreakLogic.daysBetween(DateTime(2026, 12, 11, 23, 59), DateTime(2026, 12, 12, 0, 1)),
      1,
    );
  });

  group('displayStreak', () {
    test('stays alive today and yesterday, resets after a missed day', () {
      expect(
        StreakLogic.displayStreak(
            lastActiveDay: '2026-12-12', storedStreak: 6, today: today),
        6,
      );
      expect(
        StreakLogic.displayStreak(
            lastActiveDay: '2026-12-11', storedStreak: 6, today: today),
        6,
      );
      expect(
        StreakLogic.displayStreak(
            lastActiveDay: '2026-12-10', storedStreak: 6, today: today),
        0,
      );
      expect(
        StreakLogic.displayStreak(
            lastActiveDay: null, storedStreak: 0, today: today),
        0,
      );
    });
  });
}
