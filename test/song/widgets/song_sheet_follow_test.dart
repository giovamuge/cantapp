import 'dart:async';

import 'package:cantapp/song/song.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:voice_repository/voice_repository.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

class _MockVoiceRepository extends Mock implements VoiceRepository;

class _MockVoiceFollowing extends Mock implements VoiceFollowing;

void main() {
  testWidgets('the sheet goes where the voice is', (tester) async {
    final library = _MockLibraryRepository();
    final body = [for (var i = 0; i < 60; i++) 'riga numero $i'].join('\n');
    when(() => library.watchSong(1))
        .thenAnswer((_) => Stream.value(song(body: body)));
    final positions = StreamController<VoicePosition>.broadcast();
    addTearDown(positions.close);
    final following = _MockVoiceFollowing();
    when(() => following.positions).thenAnswer((_) => positions.stream);
    when(following.stop).thenAnswer((_) async {});
    final voice = _MockVoiceRepository();
    when(
      () => voice.follow(
        lines: any(named: 'lines'),
        fromLine: any(named: 'fromLine'),
      ),
    ).thenAnswer((_) async => following);

    await tester.pumpApp(
      const SongPage(songId: 1),
      libraryRepository: library,
      voiceRepository: voice,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final context = tester.element(find.byType(SongSheet));
    final cubit = BlocProvider.of<VoiceFollowCubit>(context);
    final document = BlocProvider.of<SongCubit>(context).state.document!;
    await cubit.start(document.sungLines);
    await tester.pump();

    final height =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    // One line after the other, then far ahead and back.
    for (final line in [1, 2, 8, 9, 10, 45, 3]) {
      positions.add(VoicePosition(line: line));
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final words = find.textContaining(
        RegExp('riga numero $line\\b'),
        findRichText: true,
      );
      expect(words, findsWidgets, reason: 'line $line');
      final y = tester.getCenter(words.first).dy;
      expect(y, inInclusiveRange(0, height * 0.6), reason: 'line $line');
    }
    unawaited(cubit.stop());
    await tester.pumpWidget(const SizedBox());
  });
}
