import 'package:import_repository/import_repository.dart';
import 'package:library_repository/library_repository.dart';

/// What was read, as the library wants it.
extension ImportedSongbookX on ImportedSongbook {
  SourceKind get sourceKind => switch (kind) {
    ImportedKind.pdf => SourceKind.pdf,
    ImportedKind.image => SourceKind.image,
    ImportedKind.text => SourceKind.text,
    ImportedKind.shared => SourceKind.shared,
  };

  List<NewSong> get newSongs => [
    for (final song in songs)
      NewSong(
        title: song.title,
        body: song.body,
        artist: song.artist,
        number: song.number,
        songKey: song.songKey,
        pageStart: song.pageStart,
        pageEnd: song.pageEnd,
        score: song.score,
        categories: song.categories,
      ),
  ];
}
