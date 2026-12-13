import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/sfx_service.dart';
import '../../core/l10n/strings.dart';
import '../../core/speech/speech_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/bouncy_tap.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/motion_scope.dart';
import '../progress/progress_state.dart';
import '../settings/settings_state.dart';
import 'iq_puzzles.dart';

enum IqKind { pattern, oddOne }

/// Multiple-choice thinking rounds. A wrong tap only dims that picture.
class PuzzleScreen extends ConsumerStatefulWidget {
  const PuzzleScreen({super.key, required this.kind});

  final IqKind kind;

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends ConsumerState<PuzzleScreen> {
  final MascotController _mascot = MascotController();
  late final List<PatternRound> _patterns;
  late final List<OddRound> _odds;
  int _index = 0;
  final Set<String> _wrong = {};
  String? _solved;
  bool _finished = false;
  int _generation = 0;

  int get _count =>
      widget.kind == IqKind.pattern ? _patterns.length : _odds.length;

  String get _hintKey =>
      widget.kind == IqKind.pattern ? 'patternHint' : 'oddHint';

  String get _titleKey =>
      widget.kind == IqKind.pattern ? 'pattern' : 'oddOne';

  @override
  void initState() {
    super.initState();
    final rnd = math.Random();
    _patterns = buildPatternRounds(rnd);
    _odds = buildOddRounds(rnd);
    _speakSoon();
  }

  @override
  void dispose() {
    _generation++;
    _mascot.dispose();
    super.dispose();
  }

  void _speakSoon() {
    final gen = ++_generation;
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted && gen == _generation) _speak();
    });
  }

  void _speak() {
    final lang = ref.read(settingsProvider).lang;
    ref.read(speechControllerProvider.notifier).speak(L10n(lang).t(_hintKey), lang);
  }

  void _answer(String id) {
    if (_solved != null || _finished || _wrong.contains(id)) return;
    final correct = widget.kind == IqKind.pattern
        ? _patterns[_index].answer
        : _odds[_index].odd;
    final lang = ref.read(settingsProvider).lang;
    final l = L10n(lang);
    final speech = ref.read(speechControllerProvider.notifier);
    if (id == correct) {
      setState(() => _solved = id);
      _mascot.cheer();
      ref.read(sfxProvider)(Sfx.correct);
      ref.read(progressProvider.notifier).recordLearn('iq:${widget.kind.name}:$_index:$id');
      speech.speak(l.t('yesGreat'), lang);
      final gen = _generation;
      Future<void>.delayed(const Duration(milliseconds: 1400), () {
        if (!mounted || gen != _generation) return;
        if (_index + 1 >= _count) {
          setState(() => _finished = true);
          ref.read(progressProvider.notifier).completeQuiz();
          ref.read(sfxProvider)(Sfx.cheer);
        } else {
          setState(() {
            _index++;
            _wrong.clear();
            _solved = null;
          });
          _speakSoon();
        }
      });
    } else {
      setState(() => _wrong.add(id));
      _mascot.oops();
      ref.read(sfxProvider)(Sfx.oops);
      speech.speak(l.t('tryAgain'), lang);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(settingsProvider.select((s) => s.lang));
    final l = L10n(lang);
    return FunScaffold(
      title: l.t(_titleKey),
      showStats: true,
      body: _finished ? _finishedView(l) : _round(l),
    );
  }

  void _restart() {
    final rnd = math.Random();
    setState(() {
      if (widget.kind == IqKind.pattern) {
        _patterns
          ..clear()
          ..addAll(buildPatternRounds(rnd));
      } else {
        _odds
          ..clear()
          ..addAll(buildOddRounds(rnd));
      }
      _index = 0;
      _wrong.clear();
      _solved = null;
      _finished = false;
    });
    _speakSoon();
  }

  Widget _finishedView(L10n l) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? Colors.white : const Color(0xFF2B2250);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Mascot(size: 150, controller: _mascot),
          const SizedBox(height: 8),
          Text('⭐⭐⭐⭐⭐', style: emojiStyle(36)),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              l.t('quizDone'),
              textAlign: TextAlign.center,
              style: funStyle(size: 30, weight: 700, color: textColor),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.replay_rounded),
                label: Text(l.t('playAgain'), style: funStyle(size: 20, weight: 700)),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                icon: const Icon(Icons.home_rounded),
                label: Text(l.t('home'), style: funStyle(size: 20, weight: 700)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _round(L10n l) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? Colors.white : const Color(0xFF2B2250);
    final choices = widget.kind == IqKind.pattern
        ? _patterns[_index].choices
        : _odds[_index].items;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Mascot(size: 88, controller: _mascot),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: dark ? const Color(0xFF2B2358) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      l.t(_hintKey),
                      style: funStyle(size: 22, weight: 700, color: textColor),
                    ),
                  ),
                ),
              ],
            ),
            if (widget.kind == IqKind.pattern) ...[
              const SizedBox(height: 16),
              _Sequence(emojis: _patterns[_index].sequence),
            ],
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _speak,
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(l.t('hearAgain'), style: funStyle(size: 18, weight: 600)),
              ),
            ),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: choices.length <= 3 ? 3 : 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1,
              children: [
                for (final emoji in choices)
                  _Choice(
                    emoji: emoji,
                    dimmed: _wrong.contains(emoji),
                    solved: _solved == emoji,
                    onTap: () => _answer(emoji),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Sequence extends StatelessWidget {
  const _Sequence({required this.emojis});

  final List<String> emojis;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final emoji in emojis)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(emoji, style: emojiStyle(42)),
            ),
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF2B2358) : Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text('?', style: funStyle(size: 28, weight: 700)),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.emoji,
    required this.dimmed,
    required this.solved,
    required this.onTap,
  });

  final String emoji;
  final bool dimmed;
  final bool solved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduce = MotionScope.reduceOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedOpacity(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 200),
      opacity: dimmed ? 0.35 : 1,
      child: BouncyTap(
        semanticLabel: emoji,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF2B2358) : Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: solved ? const Color(0xFF2FCB8E) : Colors.black12,
              width: solved ? 6 : 2,
            ),
          ),
          child: Center(child: Text(emoji, style: emojiStyle(56))),
        ),
      ),
    );
  }
}

