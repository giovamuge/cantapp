import 'package:equatable/equatable.dart';
import 'package:song_format/song_format.dart';

/// A song to add to the library.
class NewSong extends Equatable {
  const new({
    required this.title,
    required this.body,
    this.artist,
    this.number,
    this.songKey,
    this.pageStart,
    this.pageEnd,
    this.score = const [],
    this.categories = const [],
  });

  final String title;

  /// ChordPro source.
  final String body;
  final String? artist;

  /// Number of the song in its songbook, as printed.
  final String? number;

  /// Key in English notation (`G`, `Em`).
  final String? songKey;
  final int? pageStart;
  final int? pageEnd;

  /// Where its sheet music is in the original, when it is written so.
  final List<ScorePart> score;

  /// Names of its categories; those that are not there yet are made.
  final List<String> categories;

  @override
  List<Object?> get props => [
    title,
    body,
    artist,
    number,
    songKey,
    pageStart,
    pageEnd,
    score,
    categories,
  ];
}
