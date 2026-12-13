import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/sfx_service.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/app_language.dart';
import '../../core/speech/speech_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/bouncy_tap.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/motion_scope.dart';
import '../progress/progress_state.dart';
import '../settings/settings_state.dart';
import 'quiz_engine.dart';

/// Five gentle rounds: hear a prompt, tap the answer. A wrong tap only gets
/// encouragement; there is no score loss and no failure screen.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.kind});

  final QuizKind kind;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  final MascotController _mascot = MascotController();
  late List<QuizRound> _rounds;
  int _index = 0;
  final Set<String> _wrong = {};
  String? _solved;
  bool _finished = false;
  int _generation = 0;

  AppLang get _ui => ref.read(settingsProvider).lang;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  @override
  void dispose() {
    _generation++;
    _mascot.dispose();
    super.dispose();
  }

  void _newGame() {
    _rounds = buildQuiz(widget.kind, _ui);
    _index = 0;
    _finished = false;
    _startRound();
  }

  void _startRound() {
    _wrong.clear();
    _solved = null;
    final gen = ++_generation;
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted && gen == _generation) _speakPrompt();
    });
  }

  void _speakPrompt() {
    final r = _rounds[_index];
    ref.read(speechControllerProvider.notifier).speak(r.prompt, r.speechLang);
  }

  void _answer(QuizOption option) {
    if (_solved != null || _finished) return;
    final round = _rounds[_index];
    final speech = ref.read(speechControllerProvider.notifier);
    final l = L10n(_ui);
    if (option.id == round.correct.id) {
      setState(() => _solved = option.id);
      _mascot.cheer();
      ref.read(sfxProvider)(Sfx.correct);
      ref.read(progressProvider.notifier).recordLearn(option.itemId);
      speech.speak(l.t('yesGreat'), _ui);
      final gen = _generation;
      Future<void>.delayed(const Duration(milliseconds: 1900), () {
        if (!mounted || gen != _generation) return;
        if (_index + 1 >= _rounds.length) {
          setState(() => _finished = true);
          ref.read(progressProvider.notifier).completeQuiz();
        } else {
          setState(() => _index++);
          _startRound();
        }
      });
    } else {
      setState(() => _wrong.add(option.id));
      _mascot.oops();
      ref.read(sfxProvider)(Sfx.oops);
      speech.speak(l.t('tryAgain'), _ui);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(settingsProvider.select((s) => s.lang));
    final l = L10n(ui);
    return FunScaffold(
      title: l.t(widget.kind.titleKey),
      showStats: true,
      body: _finished ? _buildDone(l) : _buildRound(l),
    );
  }

  Widget _buildDone(L10n l) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Mascot(size: 160, controller: _mascot),
          const SizedBox(height: 8),
          Text('⭐⭐⭐⭐⭐', style: emojiStyle(40)),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              l.t('quizDone'),
              textAlign: TextAlign.center,
              style: funStyle(
                size: 30,
                weight: 700,
                color: dark ? Colors.white : const Color(0xFF2B2250),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.replay_rounded),
                label: Text(l.t('playAgain'), style: funStyle(size: 20, weight: 700)),
                onPressed: () => setState(_newGame),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.home_rounded),
                label: Text(l.t('home'), style: funStyle(size: 20, weight: 700)),
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRound(L10n l) {
    final round = _rounds[_index];
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? Colors.white : const Color(0xFF2B2250);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _rounds.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      i < _index || (i == _index && _solved != null) ? '⭐' : '⚪',
                      style: emojiStyle(22),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Mascot(size: 96, controller: _mascot),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: dark ? const Color(0xFF2B2358) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      round.prompt,
                      key: const ValueKey('quiz-prompt'),
                      style: funStyle(size: 24, weight: 700, color: textColor).copyWith(
                        fontFamilyFallback: const [
                          'NotoSansTelugu',
                          'NotoSansDevanagari',
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _speakPrompt,
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(l.t('hearAgain'), style: funStyle(size: 18, weight: 600)),
              ),
            ),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.15,
              children: [
                for (var i = 0; i < round.options.length; i++)
                  _OptionTile(
                    key: ValueKey('option-${round.options[i].id}'),
                    option: round.options[i],
                    color: Palette.tile(i + _index, Theme.of(context).brightness),
                    dimmed: _wrong.contains(round.options[i].id),
                    solved: _solved == round.options[i].id,
                    onTap: () => _answer(round.options[i]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.option,
    required this.color,
    required this.dimmed,
    required this.solved,
    required this.onTap,
  });

  final QuizOption option;
  final Color color;
  final bool dimmed;
  final bool solved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduce = MotionScope.reduceOf(context);
    Widget content;
    switch (option.style) {
      case OptionStyle.text:
        content = FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              option.display,
              style: option.family == null
                  ? funStyle(size: 64, weight: 700, color: Colors.white)
                  : scriptStyle(option.family!, size: 64, weight: 700, color: Colors.white),
            ),
          ),
        );
      case OptionStyle.emoji:
        content = FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(option.display, style: emojiStyle(72)),
        );
      case OptionStyle.swatch:
        content = const SizedBox.shrink();
    }
    final bg = option.style == OptionStyle.swatch
        ? Color(option.colorValue!)
        : option.style == OptionStyle.emoji
            ? Colors.white.withValues(alpha: 0.92)
            : color;
    return AnimatedOpacity(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 250),
      opacity: dimmed ? 0.35 : 1,
      child: BouncyTap(
        semanticLabel: option.spokenName,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: solved ? const Color(0xFF2FCB8E) : Colors.black12,
              width: solved ? 6 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (option.style == OptionStyle.swatch ? bg : color)
                    .withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Center(child: content),
              if (solved)
                Positioned(
                  top: 8,
                  right: 12,
                  child: Text('✅', style: emojiStyle(28)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
