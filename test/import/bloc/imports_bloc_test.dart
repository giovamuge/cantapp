import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/import/import.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:import_repository/import_repository.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockImportRepository extends Mock implements ImportRepository;

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(ImportsBloc, () {
    const imported = ImportedSongbook(
      title: '',
      kind: ImportedKind.pdf,
      songs: [
        SongDraft(title: 'Luce', body: '[C]Apri'),
        SongDraft(title: 'Ponte', body: 'Ci vediamo'),
      ],
    );
    late ImportRepository importRepository;
    late LibraryRepository libraryRepository;
    late ImportSource source;

    setUpAll(() {
      registerFallbackValue(ImportSource.temporary('/x', name: 'x'));
      registerFallbackValue(imported);
      registerFallbackValue(SourceKind.pdf);
    });

    setUp(() {
      importRepository = _MockImportRepository();
      libraryRepository = _MockLibraryRepository();
      source = ImportSource.temporary('/canti.pdf', name: 'canti.pdf');
      when(() => importRepository.discard(any())).thenAnswer((_) async {});
      when(
        () =>
            importRepository.read(any(), onProgress: any(named: 'onProgress')),
      ).thenAnswer((call) async {
        (call.namedArguments[#onProgress] as void Function(ReadingProgress))
          ..call(const ReadingStarted('/canti.pdf'))
          ..call(const ReadingPages(page: 1, pageCount: 2))
          ..call(const ReadingSongs());
        return imported;
      });
    });

    void whenSaved(Future<int> Function() answer) => when(
      () => libraryRepository.addSongbook(
        title: any(named: 'title'),
        kind: any(named: 'kind'),
        songs: any(named: 'songs'),
        sourceFile: any(named: 'sourceFile'),
        pageCount: any(named: 'pageCount'),
      ),
    ).thenAnswer((_) => answer());

    ImportsBloc build() => ImportsBloc(
      importRepository: importRepository,
      libraryRepository: libraryRepository,
      defaultTitle: 'Condivisione',
    );

    blocTest<ImportsBloc, ImportsState>(
      'tells every step until the songbook is in the library',
      setUp: () => whenSaved(() async => 9),
      build: build,
      act: (bloc) => bloc.add(ImportsSourcesAdded([source])),
      expect: () {
        ImportJob job(ImportPhase phase) =>
            ImportJob(id: source.id, name: 'canti.pdf', phase: phase);
        final read = job(ImportPhase.reading)
            .copyWith(sourcePath: '/canti.pdf', page: 1, pageCount: 2);
        final found = read.copyWith(
          phase: ImportPhase.saving,
          titles: ['Luce', 'Ponte'],
          songCount: 2,
          chordCount: 1,
        );
        return [
          for (final job in [
            job(ImportPhase.queued),
            job(ImportPhase.reading),
            job(ImportPhase.reading).copyWith(sourcePath: '/canti.pdf'),
            read,
            read.copyWith(phase: ImportPhase.analyzing),
            found,
            found.copyWith(phase: ImportPhase.done, songbookId: 9),
          ])
            ImportsState(jobs: [job]),
        ];
      },
      verify: (_) => verify(
        () => libraryRepository.addSongbook(
          title: 'Condivisione',
          kind: SourceKind.pdf,
          songs: any(named: 'songs'),
          sourceFile: any(named: 'sourceFile'),
          pageCount: any(named: 'pageCount'),
        ),
      ).called(1),
    );

    blocTest<ImportsBloc, ImportsState>(
      'throws away the file when the songbook cannot be saved',
      setUp: () => whenSaved(() async => throw Exception()),
      build: build,
      act: (bloc) => bloc.add(ImportsSourcesAdded([source])),
      errors: () => [isA<Exception>()],
      verify: (bloc) {
        expect(bloc.state.jobs.single.phase, ImportPhase.failed);
        expect(bloc.state.jobs.single.error, ImportError.unreadable);
        verify(() => importRepository.discard(imported)).called(1);
      },
    );

    blocTest<ImportsBloc, ImportsState>(
      'says why a file cannot be read, and goes on with the next one',
      setUp: () {
        whenSaved(() async => 9);
        when(
          () => importRepository.read(
            source,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenThrow(const ImportException(ImportError.noText));
      },
      build: build,
      act: (bloc) => bloc.add(
        ImportsSourcesAdded([
          source,
          ImportSource.temporary('/b.pdf', name: 'b.pdf'),
        ]),
      ),
      errors: () => [isA<ImportException>()],
      verify: (bloc) {
        expect(bloc.state.jobs.first.error, ImportError.noText);
        expect(bloc.state.jobs.last.phase, ImportPhase.done);
      },
    );

    blocTest<ImportsBloc, ImportsState>(
      'keeps the running imports when the finished ones are dismissed',
      build: build,
      seed: () => const ImportsState(
        jobs: [
          ImportJob(id: 1, name: 'a', phase: ImportPhase.done),
          ImportJob(id: 2, name: 'b', phase: ImportPhase.reading),
        ],
      ),
      act: (bloc) => bloc.add(const ImportsFinishedDismissed()),
      expect: () => const [
        ImportsState(
          jobs: [ImportJob(id: 2, name: 'b', phase: ImportPhase.reading)],
        ),
      ],
    );
  });
}
