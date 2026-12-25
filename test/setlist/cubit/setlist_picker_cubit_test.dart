import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/setlist/setlist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(SetlistPickerCubit, () {
    late LibraryRepository repository;

    setUp(() {
      repository = _MockLibraryRepository();
      when(repository.watchSetlists).thenAnswer((_) => const Stream.empty());
      when(() => repository.createSetlist('Prova')).thenAnswer((_) async => 7);
      when(() => repository.addToSetlist(7, 3)).thenAnswer((_) async {});
    });

    blocTest<SetlistPickerCubit, SetlistPickerState>(
      'puts the song in a new setlist',
      build: () => SetlistPickerCubit(libraryRepository: repository, songId: 3),
      act: (cubit) => cubit.addToNew('Prova'),
      expect: () => [
        const SetlistPickerState(status: SetlistPickerStatus.added),
      ],
      verify: (_) => verify(() => repository.addToSetlist(7, 3)).called(1),
    );
  });
}
