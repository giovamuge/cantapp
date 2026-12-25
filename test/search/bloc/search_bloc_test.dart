import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/search/search.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(SearchBloc, () {
    final found = [songSummary(title: 'Fiume')];
    late LibraryRepository repository;

    setUp(() {
      repository = _MockLibraryRepository();
      when(() => repository.watchSongs(query: 'fiu', favoritesOnly: true))
          .thenAnswer((_) => Stream.value(found));
    });

    SearchBloc build() =>
        SearchBloc(libraryRepository: repository, favoritesOnly: true);

    blocTest<SearchBloc, SearchState>(
      'searches only the last words typed, where it was asked to',
      build: build,
      act: (bloc) => bloc
        ..add(const SearchQueryChanged('f'))
        ..add(const SearchQueryChanged('fiu')),
      wait: SearchBloc.typingPause * 2,
      expect: () => [
        const SearchState(status: SearchStatus.searching),
        SearchState(status: SearchStatus.success, songs: found),
      ],
    );

    blocTest<SearchBloc, SearchState>(
      'starts again when the words are cleared',
      build: build,
      seed: () => SearchState(status: SearchStatus.success, songs: found),
      act: (bloc) => bloc.add(const SearchQueryChanged(' ')),
      wait: SearchBloc.typingPause * 2,
      expect: () => [const SearchState()],
    );

    blocTest<SearchBloc, SearchState>(
      'fails when the library cannot be read',
      setUp: () =>
          when(() => repository.watchSongs(query: 'fiu', favoritesOnly: true))
              .thenAnswer((_) => Stream.error(Exception())),
      build: build,
      act: (bloc) => bloc.add(const SearchQueryChanged('fiu')),
      wait: SearchBloc.typingPause * 2,
      expect: () => [
        const SearchState(status: SearchStatus.searching),
        const SearchState(status: SearchStatus.failure),
      ],
      errors: () => [isA<Exception>()],
    );
  });
}
