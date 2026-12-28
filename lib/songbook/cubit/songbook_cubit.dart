import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

part 'songbook_state.dart';

/// A songbook and the index of its songs.
class SongbookCubit extends Cubit<SongbookState> {
  new({required LibraryRepository libraryRepository, required this.songbookId})
    : _libraryRepository = libraryRepository,
      super(const SongbookState()) {
    _songbook = libraryRepository
        .watchSongbook(songbookId)
        .listen(
          (songbook) => emit(state.copyWith(songbook: songbook)),
          onError: _onError,
        );
    _songs = libraryRepository
        .watchSongbookSongs(songbookId)
        .listen(
          (songs) => emit(
            state.copyWith(
              // Once deleted there is nothing to go back to.
              status: state.status == SongbookStatus.deleted
                  ? null
                  : SongbookStatus.success,
              songs: songs,
            ),
          ),
          onError: _onError,
        );
  }

  final int songbookId;
  final LibraryRepository _libraryRepository;
  late final StreamSubscription<Songbook?> _songbook;
  late final StreamSubscription<List<SongSummary>> _songs;

  void setSearch(SongbookSearch search) =>
      emit(state.copyWith(search: search, query: ''));

  void setQuery(String query) => emit(state.copyWith(query: query));

  Future<void> rename(String title) async {
    try {
      await _libraryRepository.renameSongbook(songbookId, title);
    } on Exception catch (error, stackTrace) {
      _onError(error, stackTrace);
    }
  }

  Future<void> delete() async {
    // The page keeps what it shows while it closes.
    _songbook.pause();
    _songs.pause();
    try {
      await _libraryRepository.deleteSongbook(songbookId);
      emit(state.copyWith(status: SongbookStatus.deleted));
    } on Exception catch (error, stackTrace) {
      _songbook.resume();
      _songs.resume();
      _onError(error, stackTrace);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    addError(error, stackTrace);
    emit(state.copyWith(status: SongbookStatus.failure));
  }

  @override
  Future<void> close() async {
    await Future.wait([_songbook.cancel(), _songs.cancel()]);
    await super.close();
  }
}
