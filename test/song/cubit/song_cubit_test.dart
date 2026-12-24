import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/song/song.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(SongCubit, () {
    late LibraryRepository repository;
    late StreamController<Song?> songs;

    setUp(() {
      repository = _MockLibraryRepository();
      songs = StreamController();
      addTearDown(songs.close);
      when(() => repository.watchSong(1)).thenAnswer((_) => songs.stream);
      when(
        () => repository.updatePerformance(
          1,
          transpose: any(named: 'transpose'),
          capo: any(named: 'capo'),
          scrollSpeed: any(named: 'scrollSpeed'),
          favorite: any(named: 'favorite'),
        ),
      ).thenAnswer((_) async {});
    });

    SongCubit build() => SongCubit(libraryRepository: repository, songId: 1);

    test('reads the words again only when they change', () async {
      final cubit = build();
      addTearDown(cubit.close);
      songs.add(song());
      await pumpEventQueue();
      final document = cubit.state.document;
      expect(document, isNotNull);

      songs.add(song(transpose: 2));
      await pumpEventQueue();
      expect(cubit.state.song?.transpose, 2);
      expect(cubit.state.document, same(document));

      songs.add(song(body: '[D]Gloria'));
      await pumpEventQueue();
      expect(cubit.state.document, isNot(same(document)));
    });

    blocTest<SongCubit, SongState>(
      'says when the song is not there',
      build: build,
      act: (_) => songs.add(null),
      expect: () => [const SongState(status: SongStatus.notFound)],
    );

    blocTest<SongCubit, SongState>(
      'keeps capo and speed within what makes sense',
      build: build,
      act: (cubit) async {
        await cubit.setCapo(40);
        await cubit.setScrollSpeed(0);
      },
      verify: (_) {
        verify(() => repository.updatePerformance(1, capo: SongCubit.maxCapo))
            .called(1);
        verify(
          () => repository.updatePerformance(
            1,
            scrollSpeed: SongCubit.minScrollSpeed,
          ),
        ).called(1);
      },
    );

    blocTest<SongCubit, SongState>(
      'turns the favorite around',
      build: build,
      act: (cubit) async {
        songs.add(song(favorite: true));
        await pumpEventQueue();
        await cubit.toggleFavorite();
      },
      skip: 1,
      verify: (_) =>
          verify(() => repository.updatePerformance(1, favorite: false))
              .called(1),
    );
  });
}
