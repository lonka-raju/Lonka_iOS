import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/app_language.dart';
import '../../core/speech/speech_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/bouncy_tap.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/motion_scope.dart';
import '../../core/widgets/stats_bar.dart';
import '../../core/widgets/tile_helpers.dart';
import '../../data/things.dart';
import '../draw/paint_screen.dart';
import '../games/games_screen.dart';
import '../iq/iq_hub.dart';
import '../learn/letters_screen.dart';
import '../learn/numbers_screen.dart';
import '../learn/things_screen.dart';
import '../progress/stickers_screen.dart';
import '../settings/parent_gate.dart';
import '../settings/settings_screen.dart';
import '../settings/settings_state.dart';

class _Category {
  const _Category(this.id, this.labelKey, this.glyph, this.glyphStyle, this.builder);
  final String id;
  final String labelKey;
  final String glyph;
  final _GlyphStyle glyphStyle;
  final WidgetBuilder builder;
}

enum _GlyphStyle { latin, telugu, hindi, emoji }

final _categories = <_Category>[
  _Category('abc', 'abcEnglish', 'Aa', _GlyphStyle.latin, (_) => const EnglishLettersScreen()),
  _Category('telugu', 'telugu', 'అ ఆ', _GlyphStyle.telugu,
      (_) => const ScriptLettersScreen(alphabetLang: AppLang.te)),
  _Category('hindi', 'hindi', 'अ आ', _GlyphStyle.hindi,
      (_) => const ScriptLettersScreen(alphabetLang: AppLang.hi)),
  _Category('numbers', 'numbers', '123', _GlyphStyle.latin, (_) => const NumbersScreen()),
  _Category('colors', 'colors', '🎨', _GlyphStyle.emoji,
      (_) => const ThingsScreen(kind: ThingKind.color)),
  _Category('fruits', 'fruits', '🍎', _GlyphStyle.emoji,
      (_) => const ThingsScreen(kind: ThingKind.fruit)),
  _Category('vegetables', 'vegetables', '🥕', _GlyphStyle.emoji,
      (_) => const ThingsScreen(kind: ThingKind.vegetable)),
  _Category('games', 'games', '🎮', _GlyphStyle.emoji, (_) => const GamesScreen()),
  _Category('draw', 'draw', '🖊', _GlyphStyle.emoji, (_) => const PaintScreen()),
  _Category('iq', 'iq', '🧩', _GlyphStyle.emoji, (_) => const IqHubScreen()),
  _Category('stickers', 'stickers', '🏆', _GlyphStyle.emoji, (_) => const StickersScreen()),
];

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final MascotController _mascot = MascotController();

  @override
  void dispose() {
    _mascot.dispose();
    super.dispose();
  }

  Future<void> _openSettings() async {
    final gated = ref.read(settingsProvider).parentGate;
    final ok = !gated || await askParentGate(context, ref);
    if (ok && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final l = L10n(settings.lang);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? Colors.white : const Color(0xFF2B2250);

    return FunScaffold(
      showBack: false,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(child: _LanguageChooser(lang: settings.lang)),
                  IconButton(
                    key: const ValueKey('open-settings'),
                    tooltip: l.t('settings'),
                    iconSize: 30,
                    onPressed: _openSettings,
                    icon: const Icon(Icons.settings_rounded),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Mascot(
                    size: 130,
                    controller: _mascot,
                    onTap: () => ref
                        .read(speechControllerProvider.notifier)
                        .speak(l.t('hello'), settings.lang),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      decoration: BoxDecoration(
                        color: dark ? const Color(0xFF2B2358) : Colors.white,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l.t('hello'),
                              style: funStyle(size: 26, weight: 700, color: textColor)),
                          const SizedBox(height: 2),
                          Text(l.t('tapToLearn'),
                              style: funStyle(size: 16, weight: 500, color: textColor.withValues(alpha: 0.8))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                children: [
                  const StatsBar(),
                  const SizedBox(height: 6),
                  Text(
                    l.t('dailyGoal'),
                    style: funStyle(size: 16, weight: 500, color: textColor.withValues(alpha: 0.8)),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 230,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.0,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => _CategoryCard(
                  key: ValueKey('category-${_categories[i].id}'),
                  category: _categories[i],
                  index: i,
                  label: l.t(_categories[i].labelKey),
                ),
                childCount: _categories.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageChooser extends ConsumerWidget {
  const _LanguageChooser({required this.lang});

  final AppLang lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SegmentedButton<AppLang>(
      key: const ValueKey('language-chooser'),
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        visualDensity: VisualDensity.standard,
        textStyle: funStyle(size: 17, weight: 600),
      ),
      segments: [
        for (final l in AppLang.values)
          ButtonSegment(value: l, label: Text(l.nativeName)),
      ],
      selected: {lang},
      onSelectionChanged: (v) => ref.read(settingsProvider.notifier).setLang(v.first),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    super.key,
    required this.category,
    required this.index,
    required this.label,
  });

  final _Category category;
  final int index;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Palette.tile(index, Theme.of(context).brightness);
    final fg = onColor(color);
    final TextStyle glyph;
    switch (category.glyphStyle) {
      case _GlyphStyle.latin:
        glyph = funStyle(size: 58, weight: 700, color: fg);
      case _GlyphStyle.telugu:
        glyph = scriptStyle('NotoSansTelugu', size: 54, weight: 700, color: fg);
      case _GlyphStyle.hindi:
        glyph = scriptStyle('NotoSansDevanagari', size: 54, weight: 700, color: fg);
      case _GlyphStyle.emoji:
        glyph = emojiStyle(60);
    }

    final card = BouncyTap(
      semanticLabel: label,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: category.builder),
      ),
      child: TileCard(
        color: color,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(category.glyph, style: glyph),
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: funStyle(size: 23, weight: 700, color: fg)),
            ),
          ],
        ),
      ),
    );

    if (MotionScope.reduceOf(context)) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + index * 70),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform.scale(
        scale: 0.6 + 0.4 * t,
        child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
      ),
      child: card,
    );
  }
}
