import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Whether the device can speak a language.
enum VoiceAvailability { available, missing, unknown }

/// Thin seam over the platform text-to-speech engine so the app (and tests)
/// never depend on flutter_tts directly.
abstract class SpeechService {
  /// Speaks [text] with the voice for [locale] (for example `te-IN`).
  /// [rate] is a 0..1 "speed" where 0.5 is a normal speaking pace.
  Future<void> speak(
    String text, {
    required String locale,
    required double rate,
    required double pitch,
  });

  Future<void> stop();

  Future<VoiceAvailability> availability(String locale);
}

class FlutterTtsService implements SpeechService {
  FlutterTtsService([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    _ready = true;
    try {
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(false);
    } catch (e) {
      debugPrint('TTS init failed: $e');
    }
  }

  @override
  Future<void> speak(
    String text, {
    required String locale,
    required double rate,
    required double pitch,
  }) async {
    await _init();
    try {
      await _tts.stop();
      if (kIsWeb) {
        // The browser engine ignores speak() while the previous utterance is
        // still winding down, so give cancel() a moment to settle.
        await Future<void>.delayed(const Duration(milliseconds: 80));
      }
      await _tts.setLanguage(locale);
      // Browsers use 1.0 as the normal pace; Android and iOS use 0.5.
      await _tts.setSpeechRate(kIsWeb ? rate * 2 : rate);
      await _tts.setPitch(pitch);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS speak failed: $e');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('TTS stop failed: $e');
    }
  }

  @override
  Future<VoiceAvailability> availability(String locale) async {
    try {
      if (kIsWeb) {
        final voices = await _tts.getVoices;
        if (voices is! List || voices.isEmpty) return VoiceAvailability.missing;
      }
      final result = await _tts.isLanguageAvailable(locale);
      final ok = result == true || result == 1;
      return ok ? VoiceAvailability.available : VoiceAvailability.missing;
    } catch (e) {
      return VoiceAvailability.unknown;
    }
  }
}
