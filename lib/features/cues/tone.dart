import 'dart:math' as math;
import 'dart:typed_data';

/// The cues a runner hears without looking at the phone: a high single beep
/// when a run starts, a low double beep when a walk starts, and three short
/// beeps at the halfway point. Synthesised here, so there is nothing to
/// license, nothing to download, and it works with the phone in a pocket.
enum CueKind { run, walk, halfway, done }

class ToneSynth {
  const ToneSynth();

  static const sampleRate = 22050;

  Uint8List cue(CueKind kind) {
    final tones = switch (kind) {
      // frequency, milliseconds, gap after
      CueKind.run => [(880.0, 260, 0)],
      CueKind.walk => [(440.0, 180, 120), (440.0, 180, 0)],
      CueKind.halfway => [(660.0, 110, 90), (660.0, 110, 90), (660.0, 110, 0)],
      CueKind.done => [(1046.0, 200, 100), (784.0, 200, 100), (523.0, 400, 0)],
    };
    final samples = <double>[];
    for (final tone in tones) {
      final (freq, ms, gap) = tone;
      final n = (sampleRate * ms / 1000).round();
      for (var i = 0; i < n; i++) {
        final t = i / sampleRate;
        // A short fade in and out stops the beep clicking at both ends.
        final edge = math.min(1.0, math.min(i / 220.0, (n - i) / 220.0));
        samples.add(math.sin(2 * math.pi * freq * t) * 0.45 * edge);
      }
      final silence = (sampleRate * gap / 1000).round();
      for (var i = 0; i < silence; i++) {
        samples.add(0);
      }
    }
    return _wav(samples);
  }

  /// The pitch a cue is built on, so a test can tell the run beep from the
  /// walk beep without listening.
  static double pitchOf(CueKind kind) => switch (kind) {
        CueKind.run => 880,
        CueKind.walk => 440,
        CueKind.halfway => 660,
        CueKind.done => 1046,
      };

  Uint8List _wav(List<double> samples) {
    final data = ByteData(samples.length * 2);
    for (var i = 0; i < samples.length; i++) {
      final v = (samples[i] * 32767).round().clamp(-32768, 32767);
      data.setInt16(i * 2, v, Endian.little);
    }
    final header = ByteData(44);
    void ascii(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        header.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    ascii(0, 'RIFF');
    header.setUint32(4, 36 + data.lengthInBytes, Endian.little);
    ascii(8, 'WAVE');
    ascii(12, 'fmt ');
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little);
    header.setUint16(22, 1, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * 2, Endian.little);
    header.setUint16(32, 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    ascii(36, 'data');
    header.setUint32(40, data.lengthInBytes, Endian.little);
    return Uint8List.fromList([...header.buffer.asUint8List(), ...data.buffer.asUint8List()]);
  }
}
