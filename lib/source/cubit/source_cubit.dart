import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

part 'source_state.dart';

/// Finds the file a songbook was made from.
class SourceCubit extends Cubit<SourceState> {
  new({required this._libraryRepository, required this.songbookId})
    : super(const SourceInProgress());

  final int songbookId;
  final LibraryRepository _libraryRepository;

  Future<void> load() async {
    try {
      final songbook = await _libraryRepository.watchSongbook(songbookId).first;
      final path = await _libraryRepository.originalPath(songbookId);
      if (isClosed) return;
      emit(
        songbook == null || path == null
            ? const SourceFailure()
            : SourceSuccess(songbook: songbook, path: path),
      );
    } on Exception catch (error, stackTrace) {
      if (isClosed) return;
      addError(error, stackTrace);
      emit(const SourceFailure());
    }
  }
}
