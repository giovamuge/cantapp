import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/share/share.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(ShareCubit, () {
    late LibraryRepository repository;

    setUp(() => repository = _MockLibraryRepository());

    blocTest<ShareCubit, ShareState>(
      'prepares the file of a songbook',
      setUp: () =>
          when(() => repository.exportSongbook(1, name: 'Canti'))
              .thenAnswer((_) async => '/tmp/canti.cantapp'),
      build: () => ShareCubit(libraryRepository: repository),
      act: (cubit) => cubit.shareSongbook(songbook()),
      expect: () => const [
        ShareInProgress(),
        ShareReady(name: 'Canti', path: '/tmp/canti.cantapp'),
      ],
    );

    blocTest<ShareCubit, ShareState>(
      'goes back when there is nothing to share',
      setUp: () =>
          when(() => repository.exportSongs(name: 'Santo', songIds: [1]))
              .thenAnswer((_) async => null),
      build: () => ShareCubit(libraryRepository: repository),
      act: (cubit) => cubit.shareSongs(name: 'Santo', songIds: [1]),
      expect: () => const [ShareInProgress(), ShareInitial()],
    );

    blocTest<ShareCubit, ShareState>(
      'reports when the file cannot be written',
      setUp: () =>
          when(() => repository.exportSongs(name: 'Santo', songIds: [1]))
              .thenThrow(Exception()),
      build: () => ShareCubit(libraryRepository: repository),
      act: (cubit) => cubit.shareSongs(name: 'Santo', songIds: [1]),
      expect: () => const [ShareInProgress(), ShareFailure()],
      errors: () => [isA<Exception>()],
    );
  });
}
