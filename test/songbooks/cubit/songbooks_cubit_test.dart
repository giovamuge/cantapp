import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/songbooks/songbooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(SongbooksCubit, () {
    late LibraryRepository repository;

    setUp(() => repository = _MockLibraryRepository());

    blocTest<SongbooksCubit, SongbooksState>(
      'shows the songbooks',
      setUp: () =>
          when(repository.watchSongbooks)
              .thenAnswer((_) => Stream.value([songbook()])),
      build: () => SongbooksCubit(libraryRepository: repository),
      expect: () => [
        SongbooksState(
          status: SongbooksStatus.success,
          songbooks: [songbook()],
        ),
      ],
    );

    blocTest<SongbooksCubit, SongbooksState>(
      'fails when the library cannot be read',
      setUp: () =>
          when(repository.watchSongbooks)
              .thenAnswer((_) => Stream.error(Exception())),
      build: () => SongbooksCubit(libraryRepository: repository),
      expect: () => [const SongbooksState(status: SongbooksStatus.failure)],
      errors: () => [isA<Exception>()],
    );
  });
}
