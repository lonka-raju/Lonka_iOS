import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/settings_state.dart';
import 'tone_synth.dart';

enum Sfx { tap, correct, cheer, oops }

abstract class SfxService {
  Future<void> play(Sfx sfx);
}

class AudioPlayersSfx implements SfxService {
  AudioPlayer? _player;

  Uint8List _bytes(Sfx sfx) {
    switch (sfx) {
      case Sfx.tap:
        return ToneSynth.tap;
      case Sfx.correct:
        return ToneSynth.correct;
      case Sfx.cheer:
        return ToneSynth.cheer;
      case Sfx.oops:
        return ToneSynth.oops;
    }
  }

  @override
  Future<void> play(Sfx sfx) async {
    try {
      final player = _player ??= AudioPlayer();
      await player.play(
        BytesSource(_bytes(sfx), mimeType: 'audio/wav'),
        volume: 0.7,
      );
    } catch (e) {
      debugPrint('SFX unavailable: $e');
    }
  }
}

class _SilentSfx implements SfxService {
  @override
  Future<void> play(Sfx sfx) async {}
}

final sfxServiceProvider = Provider<SfxService>((ref) {
  return AudioPlayersSfx();
});

/// Plays an effect only when sound effects are enabled in Settings.
final sfxProvider = Provider<Future<void> Function(Sfx)>((ref) {
  final service = ref.watch(sfxServiceProvider);
  return (sfx) async {
    if (!ref.read(settingsProvider).sfxOn) return;
    await service.play(sfx);
  };
});

SfxService silentSfx() => _SilentSfx();
