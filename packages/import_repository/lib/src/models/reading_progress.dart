import 'package:equatable/equatable.dart';

/// How far the reading of a file is.
sealed class ReadingProgress extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The original at [path] is about to be read.
final class ReadingStarted extends ReadingProgress {
  const new(this.path);

  final String path;

  @override
  List<Object> get props => [path];
}

/// [page] pages of [pageCount] were read.
final class ReadingPages extends ReadingProgress {
  const new({required this.page, required this.pageCount});

  final int page;
  final int pageCount;

  @override
  List<Object> get props => [page, pageCount];
}

/// The words are there: titles and chords are being recognized.
final class ReadingSongs extends ReadingProgress {
  const new();
}
