import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/strings.dart';
import 'core/speech/speech_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/ui.dart';
import 'core/widgets/motion_scope.dart';
import 'features/home/home_screen.dart';
import 'features/progress/celebration_host.dart';
import 'features/settings/settings_state.dart';

final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class KidsLearningApp extends ConsumerWidget {
  const KidsLearningApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l = L10n(settings.lang);

    ref.listen<VoiceHint?>(speechControllerProvider, (_, hint) {
      if (hint == null) return;
      final hintL = L10n(settings.lang);
      scaffoldMessengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 8),
            showCloseIcon: true,
            content: Text(
              hintL.format('voiceMissing', {'lang': hint.lang.nativeName}),
            ),
          ),
        );
    });

    return MaterialApp(
      title: l.t('appTitle'),
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: scaffoldMessengerKey,
      themeMode: settings.themeMode,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      builder: (context, child) {
        final systemReduce = MediaQuery.disableAnimationsOf(context);
        return MotionScope(
          reduce: settings.reduceMotion || systemReduce,
          child: CelebrationHost(child: child ?? const SizedBox.shrink()),
        );
      },
      home: const HomeScreen(),
    );
  }
}
