import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/import/import.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:import_repository/import_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockImportRepository extends Mock implements ImportRepository;

void main() {
  group(ImportFlowCubit, () {
    late ImportRepository repository;
    final source = ImportSource.temporary('/canti.pdf', name: 'canti.pdf');

    setUp(() => repository = _MockImportRepository());

    ImportFlowCubit build() => ImportFlowCubit(importRepository: repository);

    test('starts from the progress of the imports it follows', () {
      final cubit = ImportFlowCubit(
        importRepository: repository,
        following: [4],
      );
      expect(cubit.state.step, ImportStep.progress);
      expect(cubit.state.jobIds, [4]);
    });

    blocTest<ImportFlowCubit, ImportFlowState>(
      'goes to the progress of what was chosen',
      setUp: () => when(repository.pickFiles).thenAnswer((_) async => [source]),
      build: build,
      act: (cubit) => cubit.pickFiles(),
      expect: () => [
        const ImportFlowState(status: ImportFlowStatus.picking),
        ImportFlowState(
          step: ImportStep.progress,
          sources: [source],
          jobIds: [source.id],
        ),
      ],
    );

    blocTest<ImportFlowCubit, ImportFlowState>(
      'stays where it is when the user changes their mind',
      setUp: () =>
          when(() => repository.pickPhotos(title: 'Foto'))
              .thenAnswer((_) async => null),
      build: build,
      act: (cubit) => cubit.pickPhotos(title: 'Foto'),
      expect: () => const [
        ImportFlowState(status: ImportFlowStatus.picking),
        ImportFlowState(),
      ],
    );

    blocTest<ImportFlowCubit, ImportFlowState>(
      'says when the camera is not allowed',
      setUp: () =>
          when(() => repository.scanPages(title: 'Scansione'))
              .thenThrow(const PagesException(PagesError.cameraDenied)),
      build: build,
      act: (cubit) => cubit.scanPages(title: 'Scansione'),
      expect: () => const [
        ImportFlowState(status: ImportFlowStatus.picking),
        ImportFlowState(status: ImportFlowStatus.cameraDenied),
      ],
      errors: () => [isA<PagesException>()],
    );
  });
}
