import 'package:flutter_test/flutter_test.dart';
import 'package:voice_repository/voice_repository.dart';

/// Plays a script of (seconds, rms) through VoiceActivity and PhraseTracker
/// at 50 ms frames and returns the line after each segment.
List<int> run(
  PhraseTracker tracker,
  List<(double, double)> script, {
  VoiceActivity? activity,
}) {
  final vad = activity ?? VoiceActivity();
  var t = 0.0;
  final lines = <int>[];
  for (final (seconds, rms) in script) {
    for (var i = 0; i < (seconds / 0.05).round(); i++) {
      t += 0.05;
      tracker.add(t, voiced: vad.add(rms, 0.05), level: vad.level);
    }
    lines.add(tracker.line);
  }
  return lines;
}

const guitar = 0.02;
const voice = 0.09;

void main() {
  group('VoiceActivity', () {
    test('a steady guitar becomes the floor, a voice over it stands out', () {
      final vad = VoiceActivity();
      for (var i = 0; i < 200; i++) {
        vad.add(guitar, 0.05);
      }
      expect(vad.voiced, isFalse);
      for (var i = 0; i < 6; i++) {
        vad.add(voice, 0.05);
      }
      expect(vad.voiced, isTrue);
      expect(vad.meter, greaterThan(0.3));
    });
  });

  group('PhraseTracker', () {
    const warmUp = (8.0, guitar);

    test('moves one line per sung phrase, over a guitar', () {
      final tracker = PhraseTracker(lineCount: 5);
      final lines = run(tracker, [
        warmUp,
        (1.6, voice), (0.9, guitar), // line 0 sung
        (2.0, voice), (0.9, guitar), // line 1 sung
        (1.2, voice), (0.9, guitar), // line 2 sung
      ]);
      expect(lines, [0, 0, 1, 1, 2, 2, 3]);
    });

    test('a breath inside a line does not move on', () {
      final tracker = PhraseTracker(lineCount: 5);
      run(tracker, [
        warmUp,
        (1.0, voice),
        (0.2, guitar),
        (1.0, voice),
        (0.9, guitar),
      ]);
      expect(tracker.line, 1);
    });

    test('a guitar intro starting from silence is not a phrase', () {
      final tracker = PhraseTracker(lineCount: 5);
      run(tracker, [(2.0, 0.003), (8.0, guitar), (1.4, voice), (0.9, guitar)]);
      expect(tracker.line, 1);
    });

    test('short bursts never move on', () {
      final tracker = PhraseTracker(lineCount: 5);
      run(tracker, [
        warmUp,
        for (var i = 0; i < 6; i++) ...[(0.1, voice), (1.0, guitar)],
      ]);
      expect(tracker.line, 0);
    });

    test('singing with only short breaths moves on after the timeout', () {
      final tracker = PhraseTracker(lineCount: 5);
      run(tracker, [
        warmUp,
        for (var i = 0; i < 12; i++) ...[(1.0, voice), (0.15, guitar)],
      ]);
      expect(tracker.line, 1);
    });

    test('stops at the last line and restarts where the singer is', () {
      final tracker = PhraseTracker(lineCount: 2);
      run(tracker, [
        warmUp,
        for (var i = 0; i < 4; i++) ...[(1.0, voice), (0.9, guitar)],
      ]);
      expect(tracker.line, 1);
      tracker.jumpTo(0);
      expect((tracker.line, tracker.phase), (0, FollowPhase.listening));
    });
  });
}
