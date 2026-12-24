import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';
import 'package:song_format/song_format.dart';

part 'song_editor_state.dart';

/// Changes the title, the author and the words of a song, or writes a new one.
class SongEditorCubit extends Cubit<SongEditorState> {
  /// Without a [songId] the song is new, and goes to [songbookId] if given.
  new({required this._libraryRepository, this.songId, int? songbookId})
    : super(SongEditorState(songbookId: songbookId));

  final int? songId;
  final LibraryRepository _libraryRepository;

  Future<void> load() async {
    try {
      final loaded = switch (songId) {
        null => await _newSong(),
        final id => await _savedSong(id),
      };
      if (!isClosed) emit(loaded);
    } on Exception catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(state.copyWith(status: SongEditorStatus.notFound));
    }
  }

  Future<SongEditorState> _newSong() async => SongEditorState(
    status: SongEditorStatus.editing,
    songbookId: state.songbookId,
    songbooks: await _libraryRepository.watchSongbooks().first,
  );

  Future<SongEditorState> _savedSong(int id) async {
    final song = await _libraryRepository.song(id);
    return song == null
        ? const SongEditorState(status: SongEditorStatus.notFound)
        : SongEditorState(
            status: SongEditorStatus.editing,
            title: song.title,
            artist: song.artist ?? '',
            body: song.body,
            songbookId: song.songbookId,
            originalPage: song.originalKind == null
                ? null
                : song.pageStart ?? 1,
          );
  }

  /// Where a new song goes; null for no songbook.
  void chooseSongbook(int? id) => emit(state.copyWith(songbookId: () => id));

  Future<void> save({
    required String title,
    required String artist,
    required String body,
  }) async {
    if (state.status == SongEditorStatus.saving) return;
    emit(state.copyWith(status: SongEditorStatus.saving));
    final name = title.trim();
    if (name.isEmpty) {
      return emit(state.copyWith(status: SongEditorStatus.titleMissing));
    }
    final author = artist.trim().isEmpty ? null : artist.trim();
    final words = placeWrittenChords(body);
    try {
      int? added;
      if (songId case final id?) {
        await _libraryRepository.updateSongText(
          id,
          title: name,
          artist: author,
          body: words,
        );
      } else {
        added = await _libraryRepository.addSong(
          NewSong(title: name, artist: author, body: words),
          songbookId: state.songbookId,
        );
      }
      if (isClosed) return;
      emit(state.copyWith(status: SongEditorStatus.saved, addedId: added));
    } on Exception catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(state.copyWith(status: SongEditorStatus.failure));
    }
  }
}
