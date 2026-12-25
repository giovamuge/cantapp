import 'package:bloc/bloc.dart';
import 'package:cantapp/import/import.dart';
import 'package:equatable/equatable.dart';
import 'package:import_repository/import_repository.dart';
import 'package:library_repository/library_repository.dart';

part 'received_state.dart';

/// Shows what is in a file opened with the app, and adds it if the user wants.
class ReceivedCubit extends Cubit<ReceivedState> {
  new({
    required this._importRepository,
    required this._libraryRepository,
    required this._source,
  }) : super(const ReceivedReading());

  final ImportRepository _importRepository;
  final LibraryRepository _libraryRepository;
  final ImportSource _source;

  Future<void> read() async {
    try {
      final songbook = await _importRepository.read(
        _source,
        onProgress: (_) {},
      );
      if (isClosed) return await _importRepository.discard(songbook);
      emit(ReceivedReady(songbook));
    } on ImportException catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(ReceivedFailure(error.error));
    }
  }

  /// A song alone goes among the others; more make a songbook, called
  /// [defaultTitle] when it has no name.
  Future<void> add({required String defaultTitle}) async {
    final current = state;
    if (current is! ReceivedReady || current.adding) return;
    final songbook = current.songbook;
    emit(ReceivedReady(songbook, adding: true));
    try {
      final songs = songbook.newSongs;
      final alone = songs.length == 1 && songbook.sourceFile == null;
      final id = alone
          ? await _libraryRepository.addSong(songs.single)
          : await _libraryRepository.addSongbook(
              title: songbook.title.isEmpty ? defaultTitle : songbook.title,
              kind: songbook.sourceKind,
              sourceFile: songbook.sourceFile,
              pageCount: songbook.pageCount,
              songs: songs,
            );
      if (!isClosed) emit(ReceivedAdded(id: id, alone: alone));
    } on Exception catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(ReceivedReady(songbook, failed: true));
    }
  }

  /// What was not added leaves nothing behind.
  @override
  Future<void> close() async {
    if (state case ReceivedReady(:final songbook, adding: false)) {
      await _importRepository.discard(songbook);
    }
    return await super.close();
  }
}
