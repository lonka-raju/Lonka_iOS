import 'package:confetti/confetti.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/sfx_service.dart';
import '../../core/l10n/strings.dart';
import '../../core/speech/speech_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/motion_scope.dart';
import '../settings/settings_state.dart';
import 'badges.dart';
import 'progress_state.dart';

/// Overlay that shows confetti and a cheerful banner for milestones.
class CelebrationHost extends ConsumerStatefulWidget {
  const CelebrationHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CelebrationHost> createState() => _CelebrationHostState();
}

class _CelebrationHostState extends ConsumerState<CelebrationHost> {
  final ConfettiController _confetti =
      ConfettiController(duration: const Duration(seconds: 2));
  Celebration? _current;
  int _shownId = 0;

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  String _title(L10n l, Celebration c) {
    switch (c.kind) {
      case CelebrationKind.goal:
        return l.t('goalDone');
      case CelebrationKind.quiz:
        return l.t('quizDone');
      case CelebrationKind.milestone:
        return l.format('milestone', {'n': '${c.stars}'});
      case CelebrationKind.badge:
        final b = badgeById(c.badgeId ?? '');
        return '${l.t('newSticker')} ${b?.name(l.lang) ?? ''}'.trim();
    }
  }

  void _onCelebrate(Celebration? c) {
    if (c == null || c.id == _shownId) return;
    _shownId = c.id;
    final lang = ref.read(settingsProvider).lang;
    final l = L10n(lang);
    setState(() => _current = c);
    if (!MotionScope.reduceOf(context)) _confetti.play();
    ref.read(sfxProvider)(Sfx.cheer);
    ref.read(speechControllerProvider.notifier).speak(_title(l, c), lang);
    Future<void>.delayed(const Duration(milliseconds: 3200), () {
      if (mounted && _current?.id == c.id) setState(() => _current = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Celebration?>(celebrationProvider, (_, next) => _onCelebrate(next));
    final lang = ref.watch(settingsProvider.select((s) => s.lang));
    final l = L10n(lang);
    final c = _current;
    return Stack(
      children: [
        widget.child,
        if (c != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 56),
                child: Center(
                  child: _Banner(key: ValueKey(c.id), emoji: c.emoji, text: _title(l, c)),
                ),
              ),
            ),
          ),
        Align(
          alignment: Alignment.topCenter,
          child: IgnorePointer(
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.06,
              numberOfParticles: 24,
              maxBlastForce: 22,
              minBlastForce: 8,
              gravity: 0.25,
              colors: Palette.tileColors,
            ),
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({super.key, required this.emoji, required this.text});

  final String emoji;
  final String text;

  @override
  Widget build(BuildContext context) {
    final reduce = MotionScope.reduceOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final card = Material(
      elevation: 8,
      color: dark ? const Color(0xFF3A2D78) : Colors.white,
      borderRadius: BorderRadius.circular(32),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: emojiStyle(36)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                text,
                style: funStyle(
                  size: 22,
                  weight: 700,
                  color: dark ? Colors.white : const Color(0xFF2B2250),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (reduce) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(
        scale: t.clamp(0.0, 1.4),
        child: child,
      ),
      child: card,
    );
  }
}
