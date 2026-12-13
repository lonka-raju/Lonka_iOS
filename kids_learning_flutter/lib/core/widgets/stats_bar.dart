import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/progress/progress_state.dart';
import '../../features/settings/settings_state.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../ui.dart';

/// Stars, streak and daily-goal ring. [compact] fits in an AppBar.
class StatsBar extends ConsumerWidget {
  const StatsBar({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider);
    final l = L10n(ref.watch(settingsProvider.select((s) => s.lang)));
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? Colors.white : const Color(0xFF2B2250);

    Widget chip(String emoji, String text, Color color, String label) {
      return Semantics(
        label: label,
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 14, vertical: compact ? 4 : 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: dark ? 0.28 : 0.22),
            borderRadius: BorderRadius.circular(40),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                  child: Text(emoji, style: emojiStyle(compact ? 16 : 22))),
              const SizedBox(width: 6),
              Text(text,
                  style: funStyle(
                      size: compact ? 16 : 20, weight: 700, color: fg)),
            ],
          ),
        ),
      );
    }

    final goalChip = Semantics(
      label: '${l.t('dailyGoal')}: ${p.todayCount}/$dailyGoalTarget',
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 12, vertical: compact ? 3 : 6),
        decoration: BoxDecoration(
          color: Palette.mint.withValues(alpha: dark ? 0.28 : 0.22),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: compact ? 22 : 30,
              height: compact ? 22 : 30,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: p.goalProgress,
                    strokeWidth: compact ? 3.5 : 5,
                    backgroundColor: fg.withValues(alpha: 0.15),
                    color: Palette.mint,
                    strokeCap: StrokeCap.round,
                  ),
                  if (p.goalReached)
                    Icon(Icons.check_rounded, size: compact ? 14 : 20, color: fg),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${p.todayCount.clamp(0, dailyGoalTarget)}/$dailyGoalTarget',
              style: funStyle(size: compact ? 15 : 19, weight: 700, color: fg),
            ),
          ],
        ),
      ),
    );

    return Wrap(
      spacing: compact ? 6 : 10,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        chip('⭐', '${p.stars}', Palette.sunny, '${l.t('stars')}: ${p.stars}'),
        chip('🔥', '${p.displayStreak}', Palette.coral,
            '${l.t('streak')}: ${p.displayStreak}'),
        goalChip,
      ],
    );
  }
}
