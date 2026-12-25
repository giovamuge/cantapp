import 'package:equatable/equatable.dart';
import 'package:library_repository/src/models/song_summary.dart';

/// Songs in the order they will be played.
class Setlist extends Equatable {
  const new({required this.id, required this.name, this.songCount = 0});

  final int id;
  final String name;
  final int songCount;

  @override
  List<Object> get props => [id, name, songCount];
}

/// A song in its place in a setlist, where it can also be more than once.
class SetlistItem extends Equatable {
  const new({required this.entryId, required this.song, this.played = false});

  final int entryId;
  final SongSummary song;

  /// Whether the setlist has already gone past this song.
  final bool played;

  @override
  List<Object> get props => [entryId, song, played];
}
