import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../settings/settings_state.dart';
import 'badges.dart';
import 'progress_state.dart';

class StickersScreen extends ConsumerWidget {
  const StickersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider.select((s) => s.lang));
    final l = L10n(lang);
    final progress = ref.watch(progressProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? Colors.white : const Color(0xFF2B2250);

    return FunScaffold(
      title: l.t('stickers'),
      showStats: true,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              '${progress.badges.length}/${badgeDefs.length}  •  ${l.t('stickersLocked')}',
              textAlign: TextAlign.center,
              style: funStyle(size: 17, weight: 500, color: textColor.withValues(alpha: 0.8)),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 170,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.85,
              ),
              itemCount: badgeDefs.length,
              itemBuilder: (context, i) {
                final b = badgeDefs[i];
                final earned = progress.badges.contains(b.id);
                final color = Palette.tile(i, Theme.of(context).brightness);
                return Semantics(
                  label: earned ? b.name(lang) : '${l.t('sticker')} ?',
                  child: Container(
                    decoration: BoxDecoration(
                      color: dark ? const Color(0xFF2B2358) : Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: earned ? color : Colors.transparent,
                        width: 4,
                      ),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: earned
                                ? color.withValues(alpha: 0.25)
                                : textColor.withValues(alpha: 0.08),
                          ),
                          child: earned
                              ? Text(b.emoji, style: emojiStyle(44))
                              : Icon(Icons.lock_rounded,
                                  size: 34, color: textColor.withValues(alpha: 0.35)),
                        ),
                        const SizedBox(height: 8),
                        Flexible(
                          child: Text(
                            earned ? b.name(lang) : '???',
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: funStyle(
                              size: 16,
                              weight: 600,
                              color: earned ? textColor : textColor.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
