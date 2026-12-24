import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';
import 'package:song_format/song_format.dart';

part 'song_state.dart';

/// A song and how it is played.
class SongCubit extends Cubit<SongState> {
  new({required LibraryRepository libraryRepository, required this.songId})
    : _libraryRepository = libraryRepository,
      super(const SongState()) {
    _song = libraryRepository
        .watchSong(songId)
        .listen(_onSong, onError: _onError);
  }

  static const maxCapo = 9;
  static const minScrollSpeed = 1;
  static const maxScrollSpeed = 12;

  final int songId;
  final LibraryRepository _libraryRepository;
  late final StreamSubscription<Song?> _song;

  void _onSong(Song? song) {
    if (state.status == SongStatus.deleted) return;
    if (song == null) return emit(const SongState(status: SongStatus.notFound));
    emit(
      state.copyWith(
        status: SongStatus.success,
        song: song,
        // Read again only when the words change, not at every transposition.
        document: song.body == state.song?.body
            ? null
            : SongDocument.parse(song.body),
      ),
    );
  }

  /// From the sheet music to the words, and back.
  void toggleScore() => emit(state.copyWith(prefersWords: state.showsScore));

  Future<void> setTranspose(int semitones) => _change(
    () => _libraryRepository.updatePerformance(
      songId,
      transpose: normalizeTranspose(semitones),
    ),
  );

  Future<void> setCapo(int fret) => _change(
    () => _libraryRepository.updatePerformance(
      songId,
      capo: fret.clamp(0, maxCapo),
    ),
  );

  Future<void> setScrollSpeed(int speed) => _change(
    () => _libraryRepository.updatePerformance(
      songId,
      scrollSpeed: speed.clamp(minScrollSpeed, maxScrollSpeed),
    ),
  );

  Future<void> toggleFavorite() => _change(() async {
    final song = state.song;
    if (song == null) return;
    await _libraryRepository.updatePerformance(
      songId,
      favorite: !song.favorite,
    );
  });

  Future<void> delete() => _change(() async {
    await _libraryRepository.deleteSong(songId);
    if (!isClosed) emit(state.copyWith(status: SongStatus.deleted));
  });

  Future<void> _change(Future<void> Function() change) async {
    try {
      await change();
    } on Exception catch (error, stackTrace) {
      // The song on screen is still good: only the change was lost.
      addError(error, stackTrace);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    addError(error, stackTrace);
    emit(state.copyWith(status: SongStatus.failure));
  }

  @override
  Future<void> close() async {
    await _song.cancel();
    await super.close();
  }
}
