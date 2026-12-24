import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:cantapp/import/imported_songbook_x.dart';
import 'package:equatable/equatable.dart';
import 'package:import_repository/import_repository.dart';
import 'package:library_repository/library_repository.dart';

part 'imports_event.dart';
part 'imports_state.dart';

/// The imports of the whole app: they go on whatever screen is open, one at a
/// time because reading pages is heavy.
class ImportsBloc extends Bloc<ImportsEvent, ImportsState> {
  new({
    required this._importRepository,
    required this._libraryRepository,
    required this._defaultTitle,
  }) : super(const ImportsState()) {
    on<ImportsSourcesAdded>(_onSourcesAdded);
    on<ImportsFinishedDismissed>(_onFinishedDismissed);
    on<_ImportsJobStarted>(_onJobStarted, transformer: sequential());
  }

  /// How many of the recognized titles are shown.
  static const _shownTitles = 6;

  final ImportRepository _importRepository;
  final LibraryRepository _libraryRepository;

  /// Title of a songbook received without one.
  final String _defaultTitle;

  void _onSourcesAdded(ImportsSourcesAdded event, Emitter<ImportsState> emit) {
    emit(
      ImportsState(
        jobs: [
          ...state.jobs,
          for (final source in event.sources)
            ImportJob(id: source.id, name: source.name),
        ],
      ),
    );
    for (final source in event.sources) {
      add(_ImportsJobStarted(source));
    }
  }

  void _onFinishedDismissed(
    ImportsFinishedDismissed event,
    Emitter<ImportsState> emit,
  ) => emit(
    ImportsState(
      jobs: [
        for (final job in state.jobs)
          if (!job.isFinished) job,
      ],
    ),
  );

  Future<void> _onJobStarted(
    _ImportsJobStarted event,
    Emitter<ImportsState> emit,
  ) async {
    void update(ImportJob Function(ImportJob job) change) => emit(
      ImportsState(
        jobs: [
          for (final job in state.jobs)
            if (job.id == event.source.id) change(job) else job,
        ],
      ),
    );

    update((job) => job.copyWith(phase: ImportPhase.reading));
    try {
      final imported = await _importRepository.read(
        event.source,
        onProgress: (progress) => update(
          (job) => switch (progress) {
            ReadingStarted(:final path) => job.copyWith(sourcePath: path),
            ReadingPages(:final page, :final pageCount) => job.copyWith(
              page: page,
              pageCount: pageCount,
            ),
            ReadingSongs() => job.copyWith(phase: ImportPhase.analyzing),
          },
        ),
      );
      update(
        (job) => job.copyWith(
          phase: ImportPhase.saving,
          titles: [
            for (final song in imported.songs.take(_shownTitles)) song.title,
          ],
          songCount: imported.songs.length,
          chordCount: imported.songs.where((song) => song.hasChords).length,
          scoreCount: imported.songs
              .where((song) => song.score.isNotEmpty)
              .length,
        ),
      );
      final songbookId = await _save(imported);
      update(
        (job) => job.copyWith(phase: ImportPhase.done, songbookId: songbookId),
      );
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      update(
        (job) => job.copyWith(
          phase: ImportPhase.failed,
          error: error is ImportException
              ? error.error
              : ImportError.unreadable,
        ),
      );
    }
  }

  Future<int> _save(ImportedSongbook imported) async {
    try {
      return await _libraryRepository.addSongbook(
        title: imported.title.isEmpty ? _defaultTitle : imported.title,
        kind: imported.sourceKind,
        sourceFile: imported.sourceFile,
        pageCount: imported.pageCount,
        songs: imported.newSongs,
      );
    } on Object {
      await _importRepository.discard(imported);
      rethrow;
    }
  }
}
