import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

part 'setlists_state.dart';

/// All the setlists.
class SetlistsCubit extends Cubit<SetlistsState> {
  new({required LibraryRepository libraryRepository})
    : _libraryRepository = libraryRepository,
      super(const SetlistsState()) {
    _setlists = libraryRepository.watchSetlists().listen(
      (setlists) => emit(
        state.copyWith(status: SetlistsStatus.success, setlists: setlists),
      ),
      onError: _onError,
    );
  }

  final LibraryRepository _libraryRepository;
  late final StreamSubscription<List<Setlist>> _setlists;

  Future<void> create(String name) async {
    try {
      final id = await _libraryRepository.createSetlist(name);
      if (!isClosed) emit(state.copyWith(createdId: id));
    } on Exception catch (error, stackTrace) {
      _onError(error, stackTrace);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    if (isClosed) return;
    addError(error, stackTrace);
    emit(state.copyWith(status: SetlistsStatus.failure));
  }

  @override
  Future<void> close() async {
    await _setlists.cancel();
    await super.close();
  }
}
