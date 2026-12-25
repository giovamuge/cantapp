import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

part 'songbooks_state.dart';

/// The songbooks on the shelf.
class SongbooksCubit extends Cubit<SongbooksState> {
  new({required this._libraryRepository}) : super(const SongbooksState()) {
    _songbooks = _libraryRepository.watchSongbooks().listen(
      (songbooks) => emit(
        state.copyWith(status: SongbooksStatus.success, songbooks: songbooks),
      ),
      onError: _onError,
    );
  }

  final LibraryRepository _libraryRepository;
  late final StreamSubscription<List<Songbook>> _songbooks;

  Future<void> rename(int id, String title) =>
      _try(() => _libraryRepository.renameSongbook(id, title));

  Future<void> delete(int id) =>
      _try(() => _libraryRepository.deleteSongbook(id));

  Future<void> _try(Future<void> Function() change) async {
    try {
      await change();
    } on Exception catch (error, stackTrace) {
      _onError(error, stackTrace);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    if (isClosed) return;
    addError(error, stackTrace);
    emit(state.copyWith(status: SongbooksStatus.failure));
  }

  @override
  Future<void> close() async {
    await _songbooks.cancel();
    await super.close();
  }
}
