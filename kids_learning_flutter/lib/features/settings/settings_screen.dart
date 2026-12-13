import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/app_language.dart';
import '../../core/speech/speech_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui.dart';
import '../../core/widgets/fun_scaffold.dart';
import 'settings_state.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final l = L10n(s.lang);

    Widget section(String title, List<Widget> children) => Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: funStyle(size: 22, weight: 700)),
                const SizedBox(height: 8),
                ...children,
              ],
            ),
          ),
        );

    final labelStyle = funStyle(size: 18, weight: 500);

    return FunScaffold(
      title: l.t('settings'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              section(l.t('language'), [
                SegmentedButton<AppLang>(
                  showSelectedIcon: false,
                  segments: [
                    for (final lang in AppLang.values)
                      ButtonSegment(
                        value: lang,
                        label: Text(lang.nativeName,
                            style: funStyle(size: 17, weight: 600)),
                      ),
                  ],
                  selected: {s.lang},
                  onSelectionChanged: (v) => n.setLang(v.first),
                ),
              ]),
              section(l.t('theme'), [
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: const Icon(Icons.brightness_auto),
                      label: Text(l.t('themeSystem'), style: labelStyle),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode),
                      label: Text(l.t('themeLight'), style: labelStyle),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode),
                      label: Text(l.t('themeDark'), style: labelStyle),
                    ),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (v) => n.setThemeMode(v.first),
                ),
              ]),
              section(l.t('voice'), [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.t('voiceOn'), style: labelStyle),
                  value: s.voiceOn,
                  onChanged: n.setVoiceOn,
                ),
                Text('${l.t('speechSpeed')}  (${l.t('slow')} - ${l.t('fast')})',
                    style: labelStyle),
                Slider(
                  value: s.speed,
                  min: 0.1,
                  max: 0.9,
                  divisions: 16,
                  label: s.speed.toStringAsFixed(2),
                  onChanged: s.voiceOn ? n.setSpeed : null,
                ),
                Text(l.t('speechPitch'), style: labelStyle),
                Slider(
                  value: s.pitch,
                  min: 0.6,
                  max: 1.6,
                  divisions: 10,
                  label: s.pitch.toStringAsFixed(1),
                  onChanged: s.voiceOn ? n.setPitch : null,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final lang in AppLang.values)
                      OutlinedButton.icon(
                        icon: const Icon(Icons.volume_up_rounded),
                        label: Text(
                          '${l.t('testVoice')}: ${lang.nativeName}',
                          style: funStyle(size: 16, weight: 600),
                        ),
                        onPressed: s.voiceOn
                            ? () {
                                final c =
                                    ref.read(speechControllerProvider.notifier);
                                c.forgetAvailability();
                                c.speak(_testPhrase(lang), lang);
                              }
                            : null,
                      ),
                  ],
                ),
              ]),
              section(l.t('soundEffects'), [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.t('soundEffects'), style: labelStyle),
                  value: s.sfxOn,
                  onChanged: n.setSfxOn,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.t('reduceMotion'), style: labelStyle),
                  value: s.reduceMotion,
                  onChanged: n.setReduceMotion,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.t('parentGate'), style: labelStyle),
                  value: s.parentGate,
                  onChanged: n.setParentGate,
                ),
              ]),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  l.t('about'),
                  textAlign: TextAlign.center,
                  style: funStyle(size: 16, weight: 400),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _testPhrase(AppLang lang) => L10n(lang).t('testPhrase');
}
