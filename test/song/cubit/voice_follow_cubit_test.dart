import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/song/song.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:voice_repository/voice_repository.dart';

class _MockVoiceRepository extends Mock implements VoiceRepository;

class _MockVoiceFollowing extends Mock implements VoiceFollowing;

void main() {
  group(VoiceFollowCubit, () {
    // Lines 0 and 3 are not sung.
    const sungLines = {1: 'uno', 2: 'due', 4: 'tre'};
    const lines = ['uno', 'due', 'tre'];
    late VoiceRepository repository;
    late VoiceFollowing following;
    late StreamController<VoicePosition> positions;

    setUp(() {
      repository = _MockVoiceRepository();
      following = _MockVoiceFollowing();
      // A plain one would never close when nobody has listened.
      positions = StreamController.broadcast();
      addTearDown(positions.close);
      when(() => following.positions).thenAnswer((_) => positions.stream);
      when(following.stop).thenAnswer((_) async {});
      when(
        () => repository.follow(
          lines: lines,
          fromLine: any(named: 'fromLine'),
        ),
      ).thenAnswer((_) async => following);
    });

    VoiceFollowCubit build() => VoiceFollowCubit(voiceRepository: repository);

    blocTest<VoiceFollowCubit, VoiceFollowState>(
      'follows the lines of the document, from the first one on screen',
      build: build,
      act: (cubit) async {
        await cubit.start(sungLines, fromLine: 2);
        positions.add(const VoicePosition(line: 2, level: 0.5));
        await pumpEventQueue();
        await cubit.stop();
      },
      expect: () => const [
        VoiceFollowState(status: VoiceFollowStatus.starting),
        VoiceFollowState(status: VoiceFollowStatus.listening, line: 2),
        VoiceFollowState(
          status: VoiceFollowStatus.listening,
          line: 4,
          level: 0.5,
        ),
        VoiceFollowState(),
      ],
      verify: (_) {
        verify(() => repository.follow(lines: lines, fromLine: 1)).called(1);
        verify(following.stop).called(1);
      },
    );

    blocTest<VoiceFollowCubit, VoiceFollowState>(
      'says when the microphone is not allowed',
      setUp: () =>
          when(() => repository.follow(lines: lines))
              .thenThrow(const VoiceDeniedException()),
      build: build,
      act: (cubit) => cubit.start(sungLines),
      expect: () => const [
        VoiceFollowState(status: VoiceFollowStatus.starting),
        VoiceFollowState(status: VoiceFollowStatus.denied),
      ],
    );

    test('lets the microphone go when the user leaves meanwhile', () async {
      final asked = Completer<VoiceFollowing>();
      when(() => repository.follow(lines: lines))
          .thenAnswer((_) => asked.future);
      final cubit = build();
      final started = cubit.start(sungLines);
      await cubit.close();
      asked.complete(following);
      await started;
      verify(following.stop).called(1);
    });
  });
}
