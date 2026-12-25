import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

part 'setlist_state.dart';

/// A setlist and its songs, in order.
class SetlistCubit extends Cubit<SetlistState> {
  new({required LibraryRepository libraryRepository, required this.setlistId})
    : _libraryRepository = libraryRepository,
      super(const SetlistState()) {
    _setlist = libraryRepository
        .watchSetlist(setlistId)
        .listen(
          (setlist) => emit(state.copyWith(setlist: setlist)),
          onError: _onError,
        );
    _items = libraryRepository
        .watchSetlistItems(setlistId)
        .listen(
          (items) => emit(
            state.copyWith(
              status: state.status == SetlistStatus.deleted
                  ? null
                  : SetlistStatus.success,
              items: items,
            ),
          ),
          onError: _onError,
        );
  }

  final int setlistId;
  final LibraryRepository _libraryRepository;
  late final StreamSubscription<Setlist?> _setlist;
  late final StreamSubscription<List<SetlistItem>> _items;

  /// Moves the song at [from] to [to], counted without it. The new order is
  /// shown at once, before the library confirms it.
  Future<void> reorder(int from, int to) {
    final items = [...state.items];
    items.insert(to, items.removeAt(from));
    emit(state.copyWith(items: items));
    return _change(
      () => _libraryRepository.reorderSetlist([
        for (final item in items) item.entryId,
      ]),
    );
  }

  /// Takes out an entry: gone at once, like the row that was swiped away.
  Future<void> remove(int entryId) {
    emit(
      state.copyWith(
        items: [
          for (final item in state.items)
            if (item.entryId != entryId) item,
        ],
      ),
    );
    return _change(() => _libraryRepository.removeFromSetlist(entryId));
  }

  /// Remembers that the setlist has got to the song at [index].
  Future<void> moveTo(int index) => _change(
    () => _libraryRepository.setSetlistPlace(
      setlistId,
      state.items[index].entryId,
    ),
  );

  Future<void> addSong(int songId) =>
      _change(() => _libraryRepository.addToSetlist(setlistId, songId));

  Future<void> rename(String name) =>
      _change(() => _libraryRepository.renameSetlist(setlistId, name));

  Future<void> delete() => _change(() async {
    await _libraryRepository.deleteSetlist(setlistId);
    emit(state.copyWith(status: SetlistStatus.deleted));
  });

  Future<void> _change(Future<void> Function() change) async {
    try {
      await change();
    } on Exception catch (error, stackTrace) {
      _onError(error, stackTrace);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    if (isClosed) return;
    addError(error, stackTrace);
    emit(state.copyWith(status: SetlistStatus.failure));
  }

  @override
  Future<void> close() async {
    await Future.wait([_setlist.cancel(), _items.cancel()]);
    await super.close();
  }
}
