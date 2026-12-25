part of 'imports_bloc.dart';

enum ImportPhase { queued, reading, analyzing, saving, done, failed }

/// A file on its way to the library.
final class ImportJob extends Equatable {
  const new({
    required this.id,
    required this.name,
    this.phase = ImportPhase.queued,
    this.page = 0,
    this.pageCount = 0,
    this.sourcePath,
    this.titles = const [],
    this.songbookId,
    this.songCount = 0,
    this.chordCount = 0,
    this.scoreCount = 0,
    this.error,
  });

  final int id;
  final String name;
  final ImportPhase phase;

  /// Pages read so far, of [pageCount]; both 0 for text files.
  final int page;
  final int pageCount;

  /// The PDF or image being read, to show it meanwhile.
  final String? sourcePath;

  /// The first titles recognized.
  final List<String> titles;
  final int? songbookId;
  final int songCount;

  /// Songs with chords.
  final int chordCount;

  /// Songs shown as sheet music.
  final int scoreCount;
  final ImportError? error;

  bool get isFinished =>
      phase == ImportPhase.done || phase == ImportPhase.failed;

  /// 0..1 while pages are read, null when indeterminate.
  double? get progress =>
      phase == ImportPhase.reading && pageCount > 0 ? page / pageCount : null;

  ImportJob copyWith({
    ImportPhase? phase,
    int? page,
    int? pageCount,
    String? sourcePath,
    List<String>? titles,
    int? songbookId,
    int? songCount,
    int? chordCount,
    int? scoreCount,
    ImportError? error,
  }) => ImportJob(
    id: id,
    name: name,
    phase: phase ?? this.phase,
    page: page ?? this.page,
    pageCount: pageCount ?? this.pageCount,
    sourcePath: sourcePath ?? this.sourcePath,
    titles: titles ?? this.titles,
    songbookId: songbookId ?? this.songbookId,
    songCount: songCount ?? this.songCount,
    chordCount: chordCount ?? this.chordCount,
    scoreCount: scoreCount ?? this.scoreCount,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    phase,
    page,
    pageCount,
    sourcePath,
    titles,
    songbookId,
    songCount,
    chordCount,
    scoreCount,
    error,
  ];
}

final class ImportsState extends Equatable {
  const new({this.jobs = const []});

  final List<ImportJob> jobs;

  @override
  List<Object> get props => [jobs];
}
