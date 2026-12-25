import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

part 'setlist_picker_state.dart';

/// Puts a song in a setlist the user picks, or in a new one.
class SetlistPickerCubit extends Cubit<SetlistPickerState> {
  new({required LibraryRepository libraryRepository, required this.songId})
    : _libraryRepository = libraryRepository,
      super(const SetlistPickerState()) {
    _setlists = libraryRepository.watchSetlists().listen(
      (setlists) => emit(state.copyWith(setlists: setlists)),
      onError: _onError,
    );
  }

  final int songId;
  final LibraryRepository _libraryRepository;
  late final StreamSubscription<List<Setlist>> _setlists;

  Future<void> addTo(int setlistId) => _add(() async => setlistId);

  Future<void> addToNew(String name) =>
      _add(() => _libraryRepository.createSetlist(name));

  Future<void> _add(Future<int> Function() setlist) async {
    try {
      await _libraryRepository.addToSetlist(await setlist(), songId);
      if (!isClosed) emit(state.copyWith(status: SetlistPickerStatus.added));
    } on Exception catch (error, stackTrace) {
      _onError(error, stackTrace);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    if (isClosed) return;
    addError(error, stackTrace);
    emit(state.copyWith(status: SetlistPickerStatus.failure));
  }

  @override
  Future<void> close() async {
    await _setlists.cancel();
    await super.close();
  }
}
