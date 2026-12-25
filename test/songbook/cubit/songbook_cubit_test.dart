import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/songbook/songbook.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  final songs = [
    songSummary(number: '2'),
    songSummary(id: 2, title: 'Fiume', number: '22'),
    songSummary(id: 3, title: '22 lune', number: '9'),
  ];

  group(SongbookCubit, () {
    late LibraryRepository repository;

    setUp(() {
      repository = _MockLibraryRepository();
      when(() => repository.watchSongbook(1))
          .thenAnswer((_) => Stream.value(songbook()));
      when(() => repository.watchSongbookSongs(1))
          .thenAnswer((_) => Stream.value(songs));
    });

    SongbookCubit build() =>
        SongbookCubit(libraryRepository: repository, songbookId: 1);

    blocTest<SongbookCubit, SongbookState>(
      'shows the songbook and its songs',
      build: build,
      expect: () => [
        SongbookState(songbook: songbook()),
        SongbookState(
          status: SongbookStatus.success,
          songbook: songbook(),
          songs: songs,
        ),
      ],
    );

    blocTest<SongbookCubit, SongbookState>(
      'is deleted once the library has deleted it',
      setUp: () =>
          when(() => repository.deleteSongbook(1)).thenAnswer((_) async {}),
      build: build,
      skip: 2,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.delete();
      },
      expect: () => [
        isA<SongbookState>().having(
          (state) => state.status,
          'status',
          SongbookStatus.deleted,
        ),
      ],
    );

    blocTest<SongbookCubit, SongbookState>(
      'forgets the words when the search closes',
      build: build,
      seed: () =>
          const SongbookState(search: SongbookSearch.text, query: 'fiu'),
      act: (cubit) => cubit.setSearch(SongbookSearch.off),
      expect: () => containsOnce(const SongbookState()),
    );
  });

  group(SongbookState, () {
    List<int> matching(SongbookSearch search, String query) => [
      for (final song in SongbookState(
        songs: songs,
        search: search,
        query: query,
      ).matching)
        song.id,
    ];

    test('without words matches every song', () {
      expect(matching(SongbookSearch.text, '  '), [1, 2, 3]);
    });

    test('by number matches how numbers begin', () {
      expect(matching(SongbookSearch.number, '2'), [1, 2]);
    });

    test('by text matches the titles and not the numbers', () {
      expect(matching(SongbookSearch.text, '22'), [3]);
    });
  });
}
