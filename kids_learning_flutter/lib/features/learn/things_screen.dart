import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/app_language.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/bouncy_tap.dart';
import '../../core/widgets/fun_scaffold.dart';
import '../../data/things.dart';
import '../settings/settings_state.dart';
import 'learn_actions.dart';

String thingsTitleKey(ThingKind kind) {
  switch (kind) {
    case ThingKind.color:
      return 'colors';
    case ThingKind.fruit:
      return 'fruits';
    case ThingKind.vegetable:
      return 'vegetables';
  }
}

class ThingsScreen extends ConsumerWidget {
  const ThingsScreen({super.key, required this.kind});

  final ThingKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider.select((s) => s.lang));
    final l = L10n(lang);
    final things = thingsOfKind(kind);
    return FunScaffold(
      title: l.t(thingsTitleKey(kind)),
      showStats: true,
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.88,
        ),
        itemCount: things.length,
        itemBuilder: (context, i) => ThingTile(
          key: ValueKey('thing-${things[i].id}'),
          thing: things[i],
          lang: lang,
          index: i,
        ),
      ),
    );
  }
}

class ThingTile extends ConsumerWidget {
  const ThingTile({
    super.key,
    required this.thing,
    required this.lang,
    required this.index,
  });

  final Thing thing;
  final AppLang lang;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final isColor = thing.kind == ThingKind.color;
    final base = isColor
        ? Color(thing.colorValue!)
        : Palette.tile(index, Theme.of(context).brightness);
    final name = thing.name(lang);
    final textColor = dark ? Colors.white : const Color(0xFF2B2250);

    return BouncyTap(
      starPop: true,
      semanticLabel: name,
      onTap: () => ref.learnTap(
        itemId: '${thing.kind.name}:${thing.id}',
        text: thing.sentence(lang),
        speechLang: lang,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF2B2358) : Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: base.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isColor ? base : base.withValues(alpha: dark ? 0.35 : 0.22),
                  borderRadius: BorderRadius.circular(22),
                  border: isColor
                      ? Border.all(
                          color: dark ? Colors.white24 : Colors.black12,
                          width: 2,
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: isColor
                    ? null
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(thing.emoji!, style: emojiStyle(86)),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(name, style: funStyle(size: 24, weight: 700, color: textColor)),
            ),
            if (lang != AppLang.en)
              Text(thing.en,
                  style: funStyle(size: 14, weight: 400, color: textColor.withValues(alpha: 0.7))),
          ],
        ),
      ),
    );
  }
}
