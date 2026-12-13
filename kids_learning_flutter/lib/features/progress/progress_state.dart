import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/prefs.dart';
import '../../core/utils/streak.dart';
import 'badges.dart';

const dailyGoalTarget = 10;

class ProgressState {
  const ProgressState({
    this.stars = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.lastActiveDay,
    this.todayKey = '',
    this.todayItems = const {},
    this.badges = const {},
    this.seen = const {},
    this.quizzesDone = 0,
    this.goalsCompleted = 0,
  });

  final int stars;

  /// Streak as of the last active day. Use [displayStreak] for the value to
  /// show, which resets after a missed day.
  final int streak;
  final int bestStreak;
  final String? lastActiveDay;
  final String todayKey;
  final Set<String> todayItems;
  final Set<String> badges;
  final Set<String> seen;
  final int quizzesDone;
  final int goalsCompleted;

  int get todayCount => todayItems.length;
  bool get goalReached => todayCount >= dailyGoalTarget;
  double get goalProgress => (todayCount / dailyGoalTarget).clamp(0, 1);

  int get displayStreak => StreakLogic.displayStreak(
        lastActiveDay: lastActiveDay,
        storedStreak: streak,
        today: StreakLogic.parseDay(todayKey) ?? DateTime.now(),
      );

  ProgressState copyWith({
    int? stars,
    int? streak,
    int? bestStreak,
    String? lastActiveDay,
    String? todayKey,
    Set<String>? todayItems,
    Set<String>? badges,
    Set<String>? seen,
    int? quizzesDone,
    int? goalsCompleted,
  }) =>
      ProgressState(
        stars: stars ?? this.stars,
        streak: streak ?? this.streak,
        bestStreak: bestStreak ?? this.bestStreak,
        lastActiveDay: lastActiveDay ?? this.lastActiveDay,
        todayKey: todayKey ?? this.todayKey,
        todayItems: todayItems ?? this.todayItems,
        badges: badges ?? this.badges,
        seen: seen ?? this.seen,
        quizzesDone: quizzesDone ?? this.quizzesDone,
        goalsCompleted: goalsCompleted ?? this.goalsCompleted,
      );
}

enum CelebrationKind { goal, badge, milestone, quiz }

class Celebration {
  const Celebration({
    required this.id,
    required this.kind,
    required this.emoji,
    this.badgeId,
    this.stars,
  });

  final int id;
  final CelebrationKind kind;
  final String emoji;
  final String? badgeId;
  final int? stars;
}

class CelebrationNotifier extends Notifier<Celebration?> {
  int _counter = 0;

  @override
  Celebration? build() => null;

  void celebrate(
    CelebrationKind kind,
    String emoji, {
    String? badgeId,
    int? stars,
  }) {
    state = Celebration(
      id: ++_counter,
      kind: kind,
      emoji: emoji,
      badgeId: badgeId,
      stars: stars,
    );
  }
}

final celebrationProvider =
    NotifierProvider<CelebrationNotifier, Celebration?>(CelebrationNotifier.new);

class ProgressNotifier extends Notifier<ProgressState> {
  static const _kStars = 'progress.stars';
  static const _kStreak = 'progress.streak';
  static const _kBest = 'progress.bestStreak';
  static const _kLast = 'progress.lastActiveDay';
  static const _kToday = 'progress.todayKey';
  static const _kTodayItems = 'progress.todayItems';
  static const _kBadges = 'progress.badges';
  static const _kSeen = 'progress.seen';
  static const _kQuizzes = 'progress.quizzes';
  static const _kGoals = 'progress.goals';

  late SharedPreferences _prefs;

  @override
  ProgressState build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final today = StreakLogic.dayKey(ref.read(clockProvider)());
    final storedDay = _prefs.getString(_kToday);
    final sameDay = storedDay == today;
    return ProgressState(
      stars: _prefs.getInt(_kStars) ?? 0,
      streak: _prefs.getInt(_kStreak) ?? 0,
      bestStreak: _prefs.getInt(_kBest) ?? 0,
      lastActiveDay: _prefs.getString(_kLast),
      todayKey: today,
      todayItems:
          sameDay ? (_prefs.getStringList(_kTodayItems) ?? []).toSet() : {},
      badges: (_prefs.getStringList(_kBadges) ?? []).toSet(),
      seen: (_prefs.getStringList(_kSeen) ?? []).toSet(),
      quizzesDone: _prefs.getInt(_kQuizzes) ?? 0,
      goalsCompleted: _prefs.getInt(_kGoals) ?? 0,
    );
  }

  /// Called whenever the child learns something (taps a tile or answers a
  /// quiz question). Awards a star, updates streak, daily goal and badges.
  void recordLearn(String itemId) {
    final now = ref.read(clockProvider)();
    final today = StreakLogic.dayKey(now);
    var s = state;
    if (s.todayKey != today) {
      s = s.copyWith(todayKey: today, todayItems: {});
    }

    final goalWasReached = s.goalReached;
    final newStars = s.stars + 1;
    final streak = StreakLogic.onActivity(
      lastActiveDay: s.lastActiveDay,
      currentStreak: s.streak,
      today: now,
    );
    s = s.copyWith(
      stars: newStars,
      streak: streak,
      bestStreak: streak > s.bestStreak ? streak : s.bestStreak,
      lastActiveDay: today,
      todayItems: {...s.todayItems, itemId},
      seen: {...s.seen, itemId},
    );

    final goalJustReached = !goalWasReached && s.goalReached;
    if (goalJustReached) {
      s = s.copyWith(goalsCompleted: s.goalsCompleted + 1);
    }

    final newBadges = [
      for (final b in badgeDefs)
        if (!s.badges.contains(b.id) && b.earned(s)) b,
    ];
    if (newBadges.isNotEmpty) {
      s = s.copyWith(badges: {...s.badges, ...newBadges.map((b) => b.id)});
    }

    state = s;
    _persist(s);

    final celebrate = ref.read(celebrationProvider.notifier);
    final standout = newBadges
        .where((b) => b.id != 'first_star' && b.id != 'goal_1')
        .toList();
    if (goalJustReached) {
      celebrate.celebrate(CelebrationKind.goal, '🎉');
    } else if (standout.isNotEmpty) {
      celebrate.celebrate(
        CelebrationKind.badge,
        standout.first.emoji,
        badgeId: standout.first.id,
      );
    } else if (newStars % 50 == 0) {
      celebrate.celebrate(CelebrationKind.milestone, '🌟', stars: newStars);
    }
  }

  void completeQuiz() {
    var s = state.copyWith(quizzesDone: state.quizzesDone + 1);
    final newBadges = [
      for (final b in badgeDefs)
        if (!s.badges.contains(b.id) && b.earned(s)) b,
    ];
    if (newBadges.isNotEmpty) {
      s = s.copyWith(badges: {...s.badges, ...newBadges.map((b) => b.id)});
    }
    state = s;
    _persist(s);
    ref.read(celebrationProvider.notifier).celebrate(
          newBadges.isNotEmpty ? CelebrationKind.badge : CelebrationKind.quiz,
          newBadges.isNotEmpty ? newBadges.first.emoji : '🏆',
          badgeId: newBadges.isNotEmpty ? newBadges.first.id : null,
        );
  }

  void _persist(ProgressState s) {
    _prefs.setInt(_kStars, s.stars);
    _prefs.setInt(_kStreak, s.streak);
    _prefs.setInt(_kBest, s.bestStreak);
    if (s.lastActiveDay != null) _prefs.setString(_kLast, s.lastActiveDay!);
    _prefs.setString(_kToday, s.todayKey);
    _prefs.setStringList(_kTodayItems, s.todayItems.toList());
    _prefs.setStringList(_kBadges, s.badges.toList());
    _prefs.setStringList(_kSeen, s.seen.toList());
    _prefs.setInt(_kQuizzes, s.quizzesDone);
    _prefs.setInt(_kGoals, s.goalsCompleted);
  }
}

final progressProvider =
    NotifierProvider<ProgressNotifier, ProgressState>(ProgressNotifier.new);
