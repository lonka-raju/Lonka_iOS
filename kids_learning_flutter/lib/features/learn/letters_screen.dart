import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/bouncy_tap.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../../core/widgets/tile_helpers.dart';
import '../../data/english_alphabet.dart';
import '../../data/script_letters.dart';
import '../settings/settings_state.dart';
import 'learn_actions.dart';

const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 210,
  mainAxisSpacing: 14,
  crossAxisSpacing: 14,
  childAspectRatio: 0.92,
);

class EnglishLettersScreen extends ConsumerWidget {
  const EnglishLettersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n(ref.watch(settingsProvider.select((s) => s.lang)));
    return FunScaffold(
      title: l.t('abcEnglish'),
      showStats: true,
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: _gridDelegate,
        itemCount: englishAlphabet.length,
        itemBuilder: (context, i) => EnglishLetterTile(
          key: ValueKey('en-tile-${englishAlphabet[i].upper}'),
          letter: englishAlphabet[i],
          color: Palette.tile(i, Theme.of(context).brightness),
        ),
      ),
    );
  }
}

/// One tile holding both the capital and the small letter as two separate
/// big tap targets, with the example picture underneath.
class EnglishLetterTile extends ConsumerWidget {
  const EnglishLetterTile({super.key, required this.letter, required this.color});

  final EnglishLetter letter;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n(ref.watch(settingsProvider.select((s) => s.lang)));

    void speak(String sentence, String itemId) => ref.learnTap(
          itemId: itemId,
          text: '$sentence. ${letter.example}.',
          speechLang: AppLang.en,
        );

    Widget plate(String glyph, String semantic, VoidCallback onTap, double size) {
      return Expanded(
        child: BouncyTap(
          starPop: true,
          semanticLabel: semantic,
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: Text(
              glyph,
              style: funStyle(
                size: size,
                weight: 700,
                color: HSLColor.fromColor(color).withLightness(0.36).toColor(),
              ),
            ),
          ),
        ),
      );
    }

    return TileCard(
      color: color,
      child: Column(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                plate(
                  letter.upper,
                  '${l.t('capital')} ${letter.upper}',
                  () => speak(letter.capitalSentence, 'en:${letter.upper}'),
                  58,
                ),
                const SizedBox(width: 8),
                plate(
                  letter.lower,
                  '${l.t('small')} ${letter.lower}',
                  () => speak(letter.smallSentence, 'en:${letter.lower}'),
                  58,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            flex: 3,
            child: BouncyTap(
              semanticLabel: letter.example,
              onTap: () => ref.learnTap(
                itemId: 'en:${letter.upper}',
                text: '${letter.example}.',
                speechLang: AppLang.en,
              ),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(letter.emoji, style: emojiStyle(34)),
                      const SizedBox(width: 6),
                      Text(
                        letter.word,
                        style: funStyle(size: 20, weight: 700, color: onColor(color)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ScriptLettersScreen extends ConsumerWidget {
  const ScriptLettersScreen({super.key, required this.alphabetLang})
      : assert(alphabetLang != AppLang.en);

  final AppLang alphabetLang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n(ref.watch(settingsProvider.select((s) => s.lang)));
    final letters = scriptAlphabet(alphabetLang);
    final brightness = Theme.of(context).brightness;

    Widget header(String text) => SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
            child: Text(text, style: funStyle(size: 24, weight: 700)),
          ),
        );

    SliverGrid grid(List<ScriptLetter> items, int offset) => SliverGrid(
          gridDelegate: _gridDelegate,
          delegate: SliverChildBuilderDelegate(
            (context, i) => ScriptLetterTile(
              key: ValueKey('${alphabetLang.code}-tile-${items[i].glyph}'),
              letter: items[i],
              lang: alphabetLang,
              color: Palette.tile(offset + i, brightness),
            ),
            childCount: items.length,
          ),
        );

    final vowels = letters.where((x) => x.group == LetterGroup.vowel).toList();
    final consonants =
        letters.where((x) => x.group == LetterGroup.consonant).toList();

    return FunScaffold(
      title: l.t(alphabetLang == AppLang.te ? 'telugu' : 'hindi'),
      showStats: true,
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverMainAxisGroup(slivers: [
              header(l.t('vowels')),
              grid(vowels, 0),
            ]),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            sliver: SliverMainAxisGroup(slivers: [
              header(l.t('consonants')),
              grid(consonants, vowels.length),
            ]),
          ),
        ],
      ),
    );
  }
}

class ScriptLetterTile extends ConsumerWidget {
  const ScriptLetterTile({
    super.key,
    required this.letter,
    required this.lang,
    required this.color,
  });

  final ScriptLetter letter;
  final AppLang lang;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final family = lang == AppLang.te ? 'NotoSansTelugu' : 'NotoSansDevanagari';
    final hasWord = letter.word != null;
    return BouncyTap(
      starPop: true,
      semanticLabel: letter.glyph,
      onTap: () => ref.learnTap(
        itemId: '${lang.code}:${letter.glyph}',
        text: letter.sentence(lang),
        speechLang: lang,
      ),
      child: TileCard(
        color: color,
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      letter.glyph,
                      style: scriptStyle(family, size: 64, weight: 700).copyWith(
                        color: HSLColor.fromColor(color).withLightness(0.36).toColor(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: hasWord
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (letter.emoji != null) ...[
                              Text(letter.emoji!, style: emojiStyle(32)),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              letter.word!,
                              style: scriptStyle(family,
                                  size: 20, weight: 700, color: onColor(color)),
                            ),
                          ],
                        ),
                      )
                    : Icon(Icons.volume_up_rounded, color: onColor(color), size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
