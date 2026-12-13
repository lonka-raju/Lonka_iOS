import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_learning/core/storage/prefs.dart';
import 'package:kids_learning/features/progress/progress_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> makeContainer(
  DateTime Function() clock, {
  Map<String, Object> initial = const {},
}) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    clockProvider.overrideWithValue(clock),
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('every learned item adds a star and starts the streak', () async {
    final c = await makeContainer(() => DateTime(2026, 12, 12));
    final n = c.read(progressProvider.notifier);
    n.recordLearn('num:1');
    n.recordLearn('num:1');
    final s = c.read(progressProvider);
    expect(s.stars, 2);
    expect(s.todayCount, 1, reason: 'daily goal counts distinct items');
    expect(s.displayStreak, 1);
    expect(s.badges, contains('first_star'));
  });

  test('daily goal of 10 distinct things triggers a celebration once', () async {
    final c = await makeContainer(() => DateTime(2026, 12, 12));
    final n = c.read(progressProvider.notifier);
    final events = <CelebrationKind>[];
    c.listen<Celebration?>(celebrationProvider, (_, next) {
      if (next != null) events.add(next.kind);
    });
    for (var i = 1; i <= 9; i++) {
      n.recordLearn('num:$i');
    }
    expect(c.read(progressProvider).goalReached, isFalse);
    n.recordLearn('num:10');
    expect(c.read(progressProvider).goalReached, isTrue);
    expect(events, contains(CelebrationKind.goal));
    expect(c.read(progressProvider).badges, contains('goal_1'));
    final before = events.length;
    n.recordLearn('num:11');
    expect(events.length, before, reason: 'no second goal celebration');
  });

  test('streak grows across days and the daily count resets', () async {
    var now = DateTime(2026, 12, 12, 10);
    final c = await makeContainer(() => now);
    final n = c.read(progressProvider.notifier);
    n.recordLearn('en:A');
    now = DateTime(2026, 12, 13, 10);
    n.recordLearn('en:B');
    var s = c.read(progressProvider);
    expect(s.streak, 2);
    expect(s.todayCount, 1);
    now = DateTime(2026, 12, 14, 10);
    n.recordLearn('en:C');
    s = c.read(progressProvider);
    expect(s.streak, 3);
    expect(s.badges, contains('streak_3'));
  });

  test('state survives an app restart via shared_preferences', () async {
    final clock = DateTime(2026, 12, 12);
    final c1 = await makeContainer(() => clock);
    final n = c1.read(progressProvider.notifier);
    for (var i = 1; i <= 5; i++) {
      n.recordLearn('num:$i');
    }
    n.completeQuiz();

    final prefs = await SharedPreferences.getInstance();
    final c2 = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      clockProvider.overrideWithValue(() => clock),
    ]);
    addTearDown(c2.dispose);
    final s = c2.read(progressProvider);
    expect(s.stars, 5);
    expect(s.todayCount, 5);
    expect(s.quizzesDone, 1);
    expect(s.badges, containsAll(['first_star', 'quiz_1']));
  });

  test('a missed day shows streak 0 but keeps stars', () async {
    final c = await makeContainer(
      () => DateTime(2026, 12, 12),
      initial: {
        'progress.stars': 40,
        'progress.streak': 5,
        'progress.bestStreak': 5,
        'progress.lastActiveDay': '2026-12-08',
        'progress.todayKey': '2026-12-08',
      },
    );
    final s = c.read(progressProvider);
    expect(s.stars, 40);
    expect(s.displayStreak, 0);
    expect(s.todayCount, 0);
  });
}
