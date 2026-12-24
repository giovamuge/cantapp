import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:voice_input/voice_input.dart';
import 'package:voice_repository/voice_repository.dart';

class _MockVoiceInput extends Mock implements VoiceInput;

void main() {
  group(VoiceRepository, () {
    late VoiceInput voiceInput;
    late StreamController<VoiceFrame> frames;
    late StreamController<String> words;
    const lines = [
      'Apri piano la finestra',
      'entra il sole del mattino',
      'canta il vento sulle case',
    ];
    late VoiceRepository repository;

    setUp(() {
      frames = StreamController.broadcast();
      words = StreamController.broadcast();
      voiceInput = _MockVoiceInput();
      when(() => voiceInput.frames).thenAnswer((_) => frames.stream);
      when(() => voiceInput.words).thenAnswer((_) => words.stream);
      when(() => voiceInput.start(lines: any(named: 'lines')))
          .thenAnswer((_) async => VoiceStart.started);
      when(voiceInput.stop).thenAnswer((_) async {});
      repository = VoiceRepository(voiceInput: voiceInput);
    });

    tearDown(() async {
      await frames.close();
      await words.close();
    });

    test('the words that are heard say where the singer is', () async {
      final following = await repository.follow(lines: lines);
      final seen = <int>[];
      final done = following.positions.forEach((p) => seen.add(p.line));
      words.add('');
      // A loud guitar: no pause to count.
      frames.add((time: 1, rms: 0.2, zcr: 0));
      words.add('entra il sole');
      await pumpEventQueue();
      expect(seen.last, 1);
      words.add('entra il sole del mattino');
      await pumpEventQueue();
      expect(seen.last, 2);
      await following.stop();
      await done;
    });

    test('moves on when a phrase ends, and where it is told', () async {
      final following = await repository.follow(lines: lines);
      final seen = <int>[];
      final done = following.positions.forEach((p) => seen.add(p.line));
      var time = 0.0;
      for (final (count, rms) in [(20, 0.001), (30, 0.2), (30, 0.001)]) {
        for (var i = 0; i < count; i++) {
          frames.add((time: time += 0.05, rms: rms, zcr: 0));
        }
      }
      await pumpEventQueue();
      expect(seen.first, 0);
      expect(seen.last, 1);
      following.jumpTo(2);
      await following.stop();
      await done;
      expect(seen.last, 2);
      verify(voiceInput.stop).called(1);
    });

    test('lets go of the singer before following another', () async {
      final first = await repository.follow(lines: lines);
      final done = first.positions.drain<void>();
      final second = await repository.follow(lines: lines);
      await done;
      await first.stop(); // Too late: the second one goes on.
      verify(voiceInput.stop).called(1);
      await second.stop();
    });

    test('throws $VoiceDeniedException without permission', () async {
      when(() => voiceInput.start(lines: any(named: 'lines')))
          .thenAnswer((_) async => VoiceStart.denied);
      await expectLater(
        repository.follow(lines: lines),
        throwsA(isA<VoiceDeniedException>()),
      );
    });

    test('throws $VoiceUnavailableException without a microphone', () async {
      when(() => voiceInput.start(lines: any(named: 'lines')))
          .thenAnswer((_) async => VoiceStart.unavailable);
      await expectLater(
        repository.follow(lines: lines),
        throwsA(isA<VoiceUnavailableException>()),
      );
    });
  });
}
