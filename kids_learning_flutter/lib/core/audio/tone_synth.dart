import 'dart:math' as math;
import 'dart:typed_data';

/// One note of a generated sound effect.
class Tone {
  const Tone(this.frequency, this.seconds, {this.volume = 0.5});
  final double frequency;
  final double seconds;
  final double volume;
}

/// Builds tiny WAV sound effects entirely in code (no audio assets, nothing
/// copyrighted): soft sine tones with a fast attack and a smooth release.
class ToneSynth {
  const ToneSynth._();

  static const sampleRate = 22050;

  static Uint8List wav(List<Tone> tones) {
    final samples = <int>[];
    for (final tone in tones) {
      final count = (tone.seconds * sampleRate).round();
      final attack = math.min(count ~/ 8, 300);
      for (var i = 0; i < count; i++) {
        final t = i / sampleRate;
        final fadeIn = attack == 0 ? 1.0 : math.min(1.0, i / attack);
        final fadeOut = math.pow(1 - i / count, 1.6).toDouble();
        final wave = math.sin(2 * math.pi * tone.frequency * t) +
            0.25 * math.sin(4 * math.pi * tone.frequency * t);
        samples.add((wave / 1.25 * tone.volume * fadeIn * fadeOut * 32767).round());
      }
    }
    final dataSize = samples.length * 2;
    final bytes = ByteData(44 + dataSize);
    void ascii(int offset, String text) {
      for (var i = 0; i < text.length; i++) {
        bytes.setUint8(offset + i, text.codeUnitAt(i));
      }
    }

    ascii(0, 'RIFF');
    bytes.setUint32(4, 36 + dataSize, Endian.little);
    ascii(8, 'WAVE');
    ascii(12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little);
    bytes.setUint16(20, 1, Endian.little);
    bytes.setUint16(22, 1, Endian.little);
    bytes.setUint32(24, sampleRate, Endian.little);
    bytes.setUint32(28, sampleRate * 2, Endian.little);
    bytes.setUint16(32, 2, Endian.little);
    bytes.setUint16(34, 16, Endian.little);
    ascii(36, 'data');
    bytes.setUint32(40, dataSize, Endian.little);
    for (var i = 0; i < samples.length; i++) {
      bytes.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return bytes.buffer.asUint8List();
  }

  static final Uint8List tap = wav(const [Tone(784, 0.09, volume: 0.35)]);

  static final Uint8List correct = wav(const [
    Tone(523.25, 0.09),
    Tone(659.25, 0.09),
    Tone(783.99, 0.16),
  ]);

  static final Uint8List cheer = wav(const [
    Tone(523.25, 0.08),
    Tone(659.25, 0.08),
    Tone(783.99, 0.08),
    Tone(1046.5, 0.28),
  ]);

  /// Gentle, never harsh: two soft notes going down a little.
  static final Uint8List oops = wav(const [
    Tone(392, 0.12, volume: 0.28),
    Tone(329.63, 0.18, volume: 0.28),
  ]);
}
