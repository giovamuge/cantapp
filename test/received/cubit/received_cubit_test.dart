import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/received/received.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:import_repository/import_repository.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockImportRepository extends Mock implements ImportRepository;

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(ReceivedCubit, () {
    late ImportRepository imports;
    late LibraryRepository library;

    final source = ImportSource.temporary('/tmp/x', name: 'x.cantapp');
    const one = SongDraft(title: 'Santo', body: '[G]Santo');
    const alone = ImportedSongbook(
      title: 'Santo',
      kind: ImportedKind.shared,
      songs: [one],
    );
    const many = ImportedSongbook(
      title: '',
      kind: ImportedKind.shared,
      songs: [one, one],
    );

    setUpAll(() => registerFallbackValue(alone));

    setUp(() {
      imports = _MockImportRepository();
      library = _MockLibraryRepository();
      when(() => imports.discard(any())).thenAnswer((_) async {});
    });

    ReceivedCubit build() => ReceivedCubit(
      importRepository: imports,
      libraryRepository: library,
      source: source,
    );

    void reads(ImportedSongbook songbook) =>
        when(() => imports.read(source, onProgress: any(named: 'onProgress')))
            .thenAnswer((_) async => songbook);

    blocTest<ReceivedCubit, ReceivedState>(
      'shows what is in the file and adds nothing by itself',
      setUp: () => reads(many),
      build: build,
      act: (cubit) => cubit.read(),
      expect: () => const [ReceivedReady(many)],
      verify: (_) {
        verifyZeroInteractions(library);
        verify(() => imports.discard(many)).called(1);
      },
    );

    blocTest<ReceivedCubit, ReceivedState>(
      'adds a song alone among the others',
      setUp: () => when(
        () => library.addSong(const NewSong(title: 'Santo', body: '[G]Santo')),
      ).thenAnswer((_) async => 3),
      build: build,
      seed: () => const ReceivedReady(alone),
      act: (cubit) => cubit.add(defaultTitle: 'Ricevuti'),
      expect: () => const [
        ReceivedReady(alone, adding: true),
        ReceivedAdded(id: 3, alone: true),
      ],
    );

    blocTest<ReceivedCubit, ReceivedState>(
      'makes a songbook of more songs, with a title in any case',
      setUp: () => when(
        () => library.addSongbook(
          title: 'Ricevuti',
          kind: SourceKind.shared,
          songs: any(named: 'songs'),
        ),
      ).thenAnswer((_) async => 5),
      build: build,
      seed: () => const ReceivedReady(many),
      act: (cubit) => cubit.add(defaultTitle: 'Ricevuti'),
      expect: () => const [
        ReceivedReady(many, adding: true),
        ReceivedAdded(id: 5, alone: false),
      ],
    );

    blocTest<ReceivedCubit, ReceivedState>(
      'says why the file cannot be read',
      setUp: () =>
          when(() => imports.read(source, onProgress: any(named: 'onProgress')))
              .thenThrow(const ImportException(ImportError.damagedPackage)),
      build: build,
      act: (cubit) => cubit.read(),
      expect: () => const [ReceivedFailure(ImportError.damagedPackage)],
      errors: () => [isA<ImportException>()],
    );
  });
}
