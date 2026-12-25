import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/songs/songs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(SongsBloc, () {
    final all = [songSummary(), songSummary(id: 2, title: 'Fiume')];
    final found = [songSummary(id: 2, title: 'Fiume')];
    late LibraryRepository repository;

    setUp(() {
      repository = _MockLibraryRepository();
      when(
        () => repository.watchSongs(
          query: any(named: 'query'),
          favoritesOnly: any(named: 'favoritesOnly'),
          categoryId: any(named: 'categoryId'),
        ),
      ).thenAnswer(
        (call) => Stream.value(
          call.namedArguments[#query] == 'fiu' ||
                  call.namedArguments[#categoryId] == 7 ||
                  call.namedArguments[#favoritesOnly] == true
              ? found
              : all,
        ),
      );
    });

    SongsBloc build() => SongsBloc(libraryRepository: repository);

    blocTest<SongsBloc, SongsState>(
      'follows the songs of the library',
      build: build,
      act: (bloc) => bloc.add(const SongsSubscriptionRequested()),
      expect: () => [SongsState(status: SongsStatus.success, songs: all)],
    );

    blocTest<SongsBloc, SongsState>(
      'searches only the last words typed',
      build: build,
      act: (bloc) => bloc
        ..add(const SongsQueryChanged('f'))
        ..add(const SongsQueryChanged('fi'))
        ..add(const SongsQueryChanged('fiu')),
      wait: SongsBloc.typingPause * 2,
      expect: () => [
        const SongsState(query: 'fiu'),
        SongsState(status: SongsStatus.success, songs: found, query: 'fiu'),
      ],
    );

    blocTest<SongsBloc, SongsState>(
      'keeps the songs on screen while the filter changes',
      build: build,
      seed: () => SongsState(status: SongsStatus.success, songs: all),
      act: (bloc) => bloc.add(const SongsFavoritesFilterToggled()),
      expect: () => [
        SongsState(
          status: SongsStatus.success,
          songs: all,
          favoritesOnly: true,
        ),
        SongsState(
          status: SongsStatus.success,
          songs: found,
          favoritesOnly: true,
        ),
      ],
    );

    const christmas = Category(id: 7, name: 'Natale');
    blocTest<SongsBloc, SongsState>(
      'shows the songs of a category',
      build: build,
      seed: () => SongsState(status: SongsStatus.success, songs: all),
      act: (bloc) => bloc.add(const SongsCategoryChanged(christmas)),
      skip: 1,
      expect: () => [
        SongsState(
          status: SongsStatus.success,
          songs: found,
          category: christmas,
        ),
      ],
    );

    test('songs with one title are together', () {
      final other = songSummary(id: 3, title: 'PONTE!');
      expect(SongsState(songs: [...all, other]).titles, [
        [all.first, other],
        [all.last],
      ]);
    });

    blocTest<SongsBloc, SongsState>(
      'fails when the library cannot be read',
      setUp: () => when(
        () => repository.watchSongs(
          query: any(named: 'query'),
          favoritesOnly: any(named: 'favoritesOnly'),
          categoryId: any(named: 'categoryId'),
        ),
      ).thenAnswer((_) => Stream.error(Exception())),
      build: build,
      act: (bloc) => bloc.add(const SongsSubscriptionRequested()),
      expect: () => [const SongsState(status: SongsStatus.failure)],
      errors: () => [isA<Exception>()],
    );
  });
}
