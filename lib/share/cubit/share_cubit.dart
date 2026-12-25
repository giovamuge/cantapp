import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

part 'share_state.dart';

/// Prepares the files the user sends to other people with Cantapp.
class ShareCubit extends Cubit<ShareState> {
  new({required this._libraryRepository}) : super(const ShareInitial());

  final LibraryRepository _libraryRepository;

  Future<void> shareSongs({required String name, required List<int> songIds}) =>
      _share(
        name,
        () => _libraryRepository.exportSongs(name: name, songIds: songIds),
      );

  Future<void> shareSongbook(Songbook songbook) => _share(
    songbook.title,
    () => _libraryRepository.exportSongbook(songbook.id, name: songbook.title),
  );

  Future<void> _share(String name, Future<String?> Function() export) async {
    if (state is ShareInProgress) return;
    emit(const ShareInProgress());
    try {
      final path = await export();
      emit(
        path == null
            ? const ShareInitial()
            : ShareReady(name: name, path: path),
      );
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const ShareFailure());
    }
  }
}
