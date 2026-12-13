import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import 'settings_state.dart';

/// Shows a simple "grown-ups only" sum. Returns true when answered correctly.
Future<bool> askParentGate(BuildContext context, WidgetRef ref) async {
  final l = L10n(ref.read(settingsProvider).lang);
  final rnd = math.Random();
  final a = 3 + rnd.nextInt(7);
  final b = 4 + rnd.nextInt(6);
  final answer = a + b;
  final options = <int>{answer};
  while (options.length < 4) {
    final candidate = answer + rnd.nextInt(9) - 4;
    if (candidate > 0) options.add(candidate);
  }
  final shuffled = options.toList()..shuffle(rnd);

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text(l.t('parentGateTitle'), style: funStyle(size: 24, weight: 700)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.format('parentGateAsk', {'a': '$a', 'b': '$b'}),
            style: funStyle(size: 22, weight: 500),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              for (final o in shuffled)
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(o == answer),
                  child: Text('$o', style: funStyle(size: 22, weight: 700)),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l.t('cancel'), style: funStyle(size: 18)),
        ),
      ],
    ),
  );
  return ok ?? false;
}
