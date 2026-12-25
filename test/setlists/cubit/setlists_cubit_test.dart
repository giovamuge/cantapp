import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/setlists/setlists.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(SetlistsCubit, () {
    const setlists = [Setlist(id: 1, name: 'Sabato')];
    late LibraryRepository repository;

    setUp(() {
      repository = _MockLibraryRepository();
      when(repository.watchSetlists).thenAnswer((_) => Stream.value(setlists));
    });

    blocTest<SetlistsCubit, SetlistsState>(
      'shows the setlists and tells which one was made',
      setUp: () =>
          when(() => repository.createSetlist('Prova'))
              .thenAnswer((_) async => 7),
      build: () => SetlistsCubit(libraryRepository: repository),
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.create('Prova');
      },
      expect: () => const [
        SetlistsState(status: SetlistsStatus.success, setlists: setlists),
        SetlistsState(
          status: SetlistsStatus.success,
          setlists: setlists,
          createdId: 7,
        ),
      ],
    );
  });
}
