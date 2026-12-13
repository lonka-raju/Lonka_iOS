import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/utils/number_words.dart';
import '../../core/widgets/bouncy_tap.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../../core/widgets/tile_helpers.dart';
import '../settings/settings_state.dart';
import 'learn_actions.dart';

class NumbersScreen extends ConsumerWidget {
  const NumbersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider.select((s) => s.lang));
    final l = L10n(lang);
    final brightness = Theme.of(context).brightness;
    const bold = [0, 1, 2, 3, 4, 5];
    return FunScaffold(
      title: l.t('numbers'),
      showStats: true,
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 150,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.92,
        ),
        itemCount: 100,
        itemBuilder: (context, i) {
          final n = i + 1;
          final color = Palette.tile(bold[i % bold.length], brightness);
          final words = numberWords(n, lang);
          return BouncyTap(
            key: ValueKey('number-$n'),
            starPop: true,
            semanticLabel: '$n, $words',
            onTap: () => ref.learnTap(
              itemId: 'num:$n',
              text: numberSentence(n, lang),
              speechLang: lang,
            ),
            child: TileCard(
              color: color,
              padding: const EdgeInsets.all(6),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$n',
                          style: funStyle(size: 44, weight: 700, color: onColor(color))),
                      Text(
                        words,
                        textAlign: TextAlign.center,
                        style: funStyle(size: 14, weight: 500, color: onColor(color)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
