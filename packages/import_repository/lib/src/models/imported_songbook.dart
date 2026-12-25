import 'package:equatable/equatable.dart';
import 'package:import_repository/src/models/song_draft.dart';

/// What a file turned out to be.
enum ImportedKind { pdf, image, text, shared }

/// A file that was read, ready for the library.
class ImportedSongbook extends Equatable {
  const new({
    required this.title,
    required this.kind,
    required this.songs,
    this.sourceFile,
    this.pageCount = 0,
  });

  /// From the name of the file; empty for a package without a name.
  final String title;
  final ImportedKind kind;
  final List<SongDraft> songs;

  /// The original in the private storage, for PDFs and images.
  final String? sourceFile;
  final int pageCount;

  @override
  List<Object?> get props => [title, kind, songs, sourceFile, pageCount];
}
