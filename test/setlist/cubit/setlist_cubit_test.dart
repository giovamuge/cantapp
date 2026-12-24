import 'package:bloc_test/bloc_test.dart';
import 'package:cantapp/setlist/setlist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group(SetlistCubit, () {
    const setlist = Setlist(id: 1, name: 'Sabato', songCount: 3);
    final items = [
      for (var i = 1; i <= 3; i++)
        SetlistItem(
          entryId: i,
          song: songSummary(id: i),
        ),
    ];
    late LibraryRepository repository;

    setUp(() {
      repository = _MockLibraryRepository();
      when(() => repository.watchSetlist(1))
          .thenAnswer((_) => Stream.value(setlist));
      when(() => repository.watchSetlistItems(1))
          .thenAnswer((_) => Stream.value(items));
    });

    SetlistCubit build() =>
        SetlistCubit(libraryRepository: repository, setlistId: 1);

    SetlistState shown(List<SetlistItem> items) => SetlistState(
      status: SetlistStatus.success,
      setlist: setlist,
      items: items,
    );

    blocTest<SetlistCubit, SetlistState>(
      'shows the new order before it is saved',
      setUp: () =>
          when(() => repository.reorderSetlist([2, 3, 1]))
              .thenAnswer((_) async {}),
      build: build,
      skip: 2,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.reorder(0, 2);
      },
      expect: () => [
        shown([items[1], items[2], items[0]]),
      ],
      verify: (_) =>
          verify(() => repository.reorderSetlist([2, 3, 1])).called(1),
    );

    blocTest<SetlistCubit, SetlistState>(
      'takes a song out at once',
      setUp: () =>
          when(() => repository.removeFromSetlist(2)).thenAnswer((_) async {}),
      build: build,
      skip: 2,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.remove(2);
      },
      expect: () => [
        shown([items[0], items[2]]),
      ],
    );

    test('goes on from the first song not played', () {
      List<SetlistItem> played(int count) => [
        for (final (i, item) in items.indexed)
          SetlistItem(
            entryId: item.entryId,
            song: item.song,
            played: i < count,
          ),
      ];
      expect(shown(played(0)).place, isNull);
      expect(shown(played(2)).place, 2);
      expect(shown(played(3)).place, isNull);
    });

    blocTest<SetlistCubit, SetlistState>(
      'remembers the place by its entry',
      setUp: () =>
          when(() => repository.setSetlistPlace(1, 3)).thenAnswer((_) async {}),
      build: build,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.moveTo(2);
      },
      verify: (_) => verify(() => repository.setSetlistPlace(1, 3)).called(1),
    );
  });
}
