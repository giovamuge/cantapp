import 'package:equatable/equatable.dart';
import 'package:song_format/song_format.dart';

/// A song recognized in a file.
class SongDraft extends Equatable {
  const new({
    required this.title,
    required this.body,
    this.pageStart,
    this.pageEnd,
    this.artist,
    this.number,
    this.songKey,
    this.score = const [],
    this.categories = const [],
  });

  final String title;

  /// ChordPro text without the title directive.
  final String body;
  final int? pageStart;
  final int? pageEnd;
  final String? artist;
  final String? number;

  /// Estimated key, in English notation (`G`, `Em`).
  final String? songKey;

  /// Where its sheet music is, when it is to be read from the notes: then
  /// [body] has only the words that could be read around them.
  final List<ScorePart> score;

  /// What the songbook says it is for: "Ingresso", "Natale".
  final List<String> categories;

  /// Whether it can be played, not only sung.
  bool get hasChords => SongDocument.parse(body).hasChords;

  @override
  List<Object?> get props => [
    title,
    body,
    pageStart,
    pageEnd,
    artist,
    number,
    songKey,
    score,
    categories,
  ];
}
