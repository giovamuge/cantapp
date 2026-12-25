import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/song_editor/song_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(SongEditorCubit, () {
    late LibraryRepository repository;

    setUp(() => repository = _MockLibraryRepository());

    SongEditorCubit build() =>
        SongEditorCubit(libraryRepository: repository, songId: 1);

    blocTest<SongEditorCubit, SongEditorState>(
      'loads the song to edit',
      setUp: () =>
          when(() => repository.song(1)).thenAnswer((_) async => song()),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        SongEditorState(
          status: SongEditorStatus.editing,
          title: 'Santo',
          body: '[G]Santo',
        ),
      ],
    );

    blocTest<SongEditorCubit, SongEditorState>(
      'asks for a title every time it is missing',
      build: build,
      seed: () => const SongEditorState(status: SongEditorStatus.titleMissing),
      act: (cubit) => cubit.save(title: ' ', artist: '', body: ''),
      expect: () => const [
        SongEditorState(status: SongEditorStatus.saving),
        SongEditorState(status: SongEditorStatus.titleMissing),
      ],
    );

    blocTest<SongEditorCubit, SongEditorState>(
      'saves trimmed words, and no author when it is empty',
      setUp: () =>
          when(() => repository.updateSongText(1, title: 'Santo', body: 'x'))
              .thenAnswer((_) async {}),
      build: build,
      seed: () => const SongEditorState(status: SongEditorStatus.editing),
      act: (cubit) => cubit.save(title: ' Santo ', artist: ' ', body: 'x'),
      expect: () => const [
        SongEditorState(status: SongEditorStatus.saving),
        SongEditorState(status: SongEditorStatus.saved),
      ],
    );

    blocTest<SongEditorCubit, SongEditorState>(
      'adds a new song to the chosen songbook, its chords on the words',
      setUp: () {
        when(() => repository.watchSongbooks())
            .thenAnswer((_) => Stream.value([songbook(id: 7)]));
        when(
          () => repository.addSong(
            const NewSong(title: 'Santo', body: '[Do]Santo [Sol]santo'),
            songbookId: 7,
          ),
        ).thenAnswer((_) async => 9);
      },
      build: () => SongEditorCubit(libraryRepository: repository),
      act: (cubit) async {
        await cubit.load();
        cubit.chooseSongbook(7);
        await cubit.save(
          title: 'Santo',
          artist: '',
          body: 'Do    Sol\nSanto santo',
        );
      },
      skip: 3,
      expect: () => [
        isA<SongEditorState>()
            .having((s) => s.status, 'status', SongEditorStatus.saved)
            .having((s) => s.addedId, 'addedId', 9),
      ],
    );

    blocTest<SongEditorCubit, SongEditorState>(
      'a new song can leave the songbook it was started from',
      build: () =>
          SongEditorCubit(libraryRepository: repository, songbookId: 7),
      act: (cubit) => cubit.chooseSongbook(null),
      expect: () => const [SongEditorState()],
    );
  });
}
