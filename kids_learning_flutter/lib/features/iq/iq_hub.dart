import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/bouncy_tap.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../../core/widgets/tile_helpers.dart';
import '../settings/settings_state.dart';
import 'memory_screen.dart';
import 'puzzle_screen.dart';

class IqHubScreen extends ConsumerWidget {
  const IqHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L10n(ref.watch(settingsProvider.select((s) => s.lang)));
    final brightness = Theme.of(context).brightness;
    final games = <({String key, String glyph, Widget screen})>[
      (key: 'memory', glyph: '⭐', screen: const MemoryScreen()),
      (key: 'pattern', glyph: '🌈', screen: const PuzzleScreen(kind: IqKind.pattern)),
      (key: 'oddOne', glyph: '👑', screen: const PuzzleScreen(kind: IqKind.oddOne)),
    ];

    return FunScaffold(
      title: l.t('iqTitle'),
      showStats: true,
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 280,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.15,
        ),
        itemCount: games.length,
        itemBuilder: (context, i) {
          final game = games[i];
          final color = Palette.tile(i + 1, brightness);
          final label = l.t(game.key);
          return BouncyTap(
            key: ValueKey('iq-${game.key}'),
            semanticLabel: label,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => game.screen),
            ),
            child: TileCard(
              color: color,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(game.glyph, style: emojiStyle(52)),
                  const SizedBox(height: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: funStyle(size: 24, weight: 700, color: onColor(color)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
