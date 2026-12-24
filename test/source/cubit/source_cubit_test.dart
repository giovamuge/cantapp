import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/source/source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(SourceCubit, () {
    late LibraryRepository repository;

    setUp(() {
      repository = _MockLibraryRepository();
      when(() => repository.watchSongbook(1))
          .thenAnswer((_) => Stream.value(songbook()));
    });

    SourceCubit build() =>
        SourceCubit(libraryRepository: repository, songbookId: 1);

    blocTest<SourceCubit, SourceState>(
      'finds the original',
      setUp: () =>
          when(() => repository.originalPath(1))
              .thenAnswer((_) async => '/canti.pdf'),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [SourceSuccess(songbook: songbook(), path: '/canti.pdf')],
    );

    blocTest<SourceCubit, SourceState>(
      'fails when the original is gone',
      setUp: () =>
          when(() => repository.originalPath(1)).thenAnswer((_) async => null),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [const SourceFailure()],
    );
  });
}
