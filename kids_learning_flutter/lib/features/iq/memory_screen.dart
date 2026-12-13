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

class _CardFace {
  _CardFace(this.emoji);
  final String emoji;
  bool up = false;
  bool matched = false;
}

class MemoryScreen extends ConsumerStatefulWidget {
  const MemoryScreen({super.key});

  @override
  ConsumerState<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends ConsumerState<MemoryScreen> {
  final MascotController _mascot = MascotController();
  late List<_CardFace> _cards;
  final List<int> _open = [];
  bool _busy = false;
  bool _finished = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _deal();
    _speakSoon();
  }

  @override
  void dispose() {
    _generation++;
    _mascot.dispose();
    super.dispose();
  }

  void _deal() {
    _cards = [for (final emoji in buildMemoryDeck(math.Random())) _CardFace(emoji)];
    _open.clear();
    _busy = false;
    _finished = false;
  }

  void _speakSoon() {
    final gen = ++_generation;
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted && gen == _generation) _speak();
    });
  }

  void _speak() {
    final lang = ref.read(settingsProvider).lang;
    ref.read(speechControllerProvider.notifier).speak(L10n(lang).t('memoryHint'), lang);
  }

  void _tap(int index) {
    if (_busy || _finished) return;
    final card = _cards[index];
    if (card.up || card.matched) return;
    setState(() {
      card.up = true;
      _open.add(index);
    });
    ref.read(sfxProvider)(Sfx.tap);
    if (_open.length < 2) return;

    final a = _cards[_open[0]];
    final b = _cards[_open[1]];
    final lang = ref.read(settingsProvider).lang;
    final speech = ref.read(speechControllerProvider.notifier);
    if (a.emoji == b.emoji) {
      setState(() {
        a.matched = true;
        b.matched = true;
        _open.clear();
        _finished = _cards.every((c) => c.matched);
      });
      _mascot.cheer();
      ref.read(sfxProvider)(Sfx.correct);
      ref.read(progressProvider.notifier).recordLearn('memory:${a.emoji}');
      speech.speak(L10n(lang).t('yesGreat'), lang);
      if (_finished) {
        ref.read(progressProvider.notifier).completeQuiz();
        ref.read(sfxProvider)(Sfx.cheer);
      }
      return;
    }

    _busy = true;
    _mascot.oops();
    ref.read(sfxProvider)(Sfx.oops);
    speech.speak(L10n(lang).t('tryAgain'), lang);
    final gen = _generation;
    final first = _open[0];
    final second = _open[1];
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (!mounted || gen != _generation) return;
      setState(() {
        _cards[first].up = false;
        _cards[second].up = false;
        _open.clear();
        _busy = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n(ref.watch(settingsProvider.select((s) => s.lang)));
    return FunScaffold(
      title: l.t('memory'),
      showStats: true,
      body: _finished ? _done(l) : _board(l),
    );
  }

  Widget _done(L10n l) {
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
          Text(
            l.t('quizDone'),
            textAlign: TextAlign.center,
            style: funStyle(size: 30, weight: 700, color: textColor),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: () {
                  setState(_deal);
                  _speakSoon();
                },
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

  Widget _board(L10n l) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? Colors.white : const Color(0xFF2B2250);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              Mascot(size: 72, controller: _mascot),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.t('memoryHint'),
                  style: funStyle(size: 20, weight: 700, color: textColor),
                ),
              ),
              IconButton(
                tooltip: l.t('hearAgain'),
                onPressed: _speak,
                icon: const Icon(Icons.volume_up_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 520 ? 4 : 3;
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: _cards.length,
                itemBuilder: (context, i) {
                  final card = _cards[i];
                  final show = card.up || card.matched;
                  final color = Palette.tile(i, Theme.of(context).brightness);
                  return BouncyTap(
                    key: ValueKey('memory-$i'),
                    semanticLabel: show ? card.emoji : l.t('memory'),
                    onTap: () => _tap(i),
                    child: AnimatedContainer(
                      duration: MotionScope.reduceOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: show
                            ? (dark ? const Color(0xFF2B2358) : Colors.white)
                            : color,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: card.matched ? const Color(0xFF2FCB8E) : Colors.black12,
                          width: card.matched ? 4 : 2,
                        ),
                      ),
                      child: Text(show ? card.emoji : '⭐', style: emojiStyle(40)),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
