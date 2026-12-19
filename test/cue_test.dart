import 'package:flutter_test/flutter_test.dart';
import 'package:couchto5k/features/cues/tone.dart';

void main() {
  test('every cue is a valid, audible wav', () {
    const synth = ToneSynth();
    for (final kind in CueKind.values) {
      final wav = synth.cue(kind);
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      var peak = 0;
      for (var i = 44; i + 1 < wav.length; i += 2) {
        final v = (wav[i] | (wav[i + 1] << 8)).toSigned(16).abs();
        if (v > peak) peak = v;
      }
      expect(peak, greaterThan(3000), reason: '${kind.name} is silent');
      expect(wav.length, greaterThan(44));
    }
  });

  test('the run cue is higher than the walk cue', () {
    // The runner hears which one it is without looking at the phone, so the
    // two must not be interchangeable.
    expect(ToneSynth.pitchOf(CueKind.run), greaterThan(ToneSynth.pitchOf(CueKind.walk)));
    expect(ToneSynth.pitchOf(CueKind.halfway), greaterThan(ToneSynth.pitchOf(CueKind.walk)));
  });

  test('the walk cue is a double beep and the run cue a single one', () {
    const synth = ToneSynth();
    expect(synth.cue(CueKind.walk).length, greaterThan(synth.cue(CueKind.run).length));
  });
}
