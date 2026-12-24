import 'package:equatable/equatable.dart';
import 'package:library_repository/src/models/songbook.dart';
import 'package:song_format/song_format.dart';

/// A whole song, with how the user plays it.
class Song extends Equatable {
  const new({
    required this.id,
    required this.title,
    required this.body,
    this.artist,
    this.number,
    this.songKey,
    this.pageStart,
    this.songbookId,
    this.songbookTitle,
    this.originalKind,
    this.transpose = 0,
    this.capo = 0,
    this.scrollSpeed = 0,
    this.favorite = false,
    this.score = const [],
  });

  final int id;
  final String title;

  /// ChordPro source.
  final String body;
  final String? artist;

  /// Number of the song in its songbook, as printed.
  final String? number;

  /// Key in English notation (`G`, `Em`).
  final String? songKey;

  /// First page of the original where the song is.
  final int? pageStart;
  final int? songbookId;
  final String? songbookTitle;

  /// Kind of the original file, or null when there are no pages to look at.
  final SourceKind? originalKind;

  /// Semitones up or down.
  final int transpose;
  final int capo;

  /// Speed of the automatic scroll, 0 when never chosen.
  final int scrollSpeed;
  final bool favorite;

  /// Where its sheet music is in the original; empty when the song is words
  /// and chords.
  final List<ScorePart> score;

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    artist,
    number,
    songKey,
    pageStart,
    songbookId,
    songbookTitle,
    originalKind,
    transpose,
    capo,
    scrollSpeed,
    favorite,
    score,
  ];
}
