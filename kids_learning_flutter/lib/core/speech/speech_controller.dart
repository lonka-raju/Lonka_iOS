import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/settings_state.dart';
import '../models/app_language.dart';
import 'speech_service.dart';

final speechServiceProvider =
    Provider<SpeechService>((ref) => FlutterTtsService());

/// Set when a spoken language has no voice on this device, so the UI can show
/// a friendly hint. Each event has a new [id] so repeats still notify.
class VoiceHint {
  const VoiceHint(this.id, this.lang);
  final int id;
  final AppLang lang;
}

class SpeechController extends Notifier<VoiceHint?> {
  final Map<AppLang, VoiceAvailability> _known = {};
  final Set<AppLang> _hinted = {};
  int _hintCounter = 0;

  @override
  VoiceHint? build() => null;

  /// Speaks [text] in [lang] unless the voice is switched off in settings.
  Future<void> speak(String text, AppLang lang) async {
    final settings = ref.read(settingsProvider);
    if (!settings.voiceOn || text.trim().isEmpty) return;
    final service = ref.read(speechServiceProvider);

    final availability = await _availability(service, lang);
    if (availability == VoiceAvailability.missing) _showHint(lang);
    // Always attempt to speak: engines fall back to a default voice and the
    // browser voice list may still be loading. The hint tells grown-ups why
    // a language might sound wrong or silent.
    await service.speak(
      text,
      locale: lang.ttsLocale,
      rate: settings.speed,
      pitch: settings.pitch,
    );
  }

  Future<void> stop() => ref.read(speechServiceProvider).stop();

  /// Re-checks voices (used by the Settings "Test voice" button).
  void forgetAvailability() {
    _known.clear();
    _hinted.clear();
  }

  Future<VoiceAvailability> _availability(
      SpeechService service, AppLang lang) async {
    final cached = _known[lang];
    if (cached == VoiceAvailability.available) return cached!;
    final fresh = await service.availability(lang.ttsLocale);
    _known[lang] = fresh;
    return fresh;
  }

  void _showHint(AppLang lang) {
    if (!_hinted.add(lang)) return;
    state = VoiceHint(++_hintCounter, lang);
  }
}

final speechControllerProvider =
    NotifierProvider<SpeechController, VoiceHint?>(SpeechController.new);
