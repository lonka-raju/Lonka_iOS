import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/bouncy_tap.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../../core/widgets/tile_helpers.dart';
import '../settings/settings_state.dart';
import 'quiz_engine.dart';
import 'quiz_screen.dart';

const _icons = {
  QuizKind.lettersEn: ('🔤', 'A a'),
  QuizKind.lettersTe: ('🪔', 'అ ఆ'),
  QuizKind.lettersHi: ('🪁', 'अ आ'),
  QuizKind.numbers: ('🔢', '1 2 3'),
  QuizKind.colors: ('🎨', ''),
  QuizKind.fruits: ('🍓', ''),
  QuizKind.vegetables: ('🥕', ''),
};

class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n(ref.watch(settingsProvider.select((s) => s.lang)));
    final brightness = Theme.of(context).brightness;
    return FunScaffold(
      title: l.t('gamesTitle'),
      showStats: true,
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 260,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.15,
        ),
        itemCount: QuizKind.values.length,
        itemBuilder: (context, i) {
          final kind = QuizKind.values[i];
          final color = Palette.tile(i + 2, brightness);
          final icon = _icons[kind]!;
          return BouncyTap(
            key: ValueKey('game-${kind.name}'),
            semanticLabel: l.t(kind.titleKey),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => QuizScreen(kind: kind)),
            ),
            child: TileCard(
              color: color,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(icon.$1, style: emojiStyle(44)),
                  const SizedBox(height: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l.t(kind.titleKey),
                        textAlign: TextAlign.center,
                        style: funStyle(size: 22, weight: 700, color: onColor(color)),
                      ),
                    ),
                  ),
                  if (icon.$2.isNotEmpty)
                    Text(icon.$2,
                        style: funStyle(size: 16, weight: 500, color: onColor(color))),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
