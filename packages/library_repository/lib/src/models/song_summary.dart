import 'package:equatable/equatable.dart';
import 'package:library_repository/src/models/search_match.dart';
import 'package:library_repository/src/song_search.dart';

/// Light row for lists: never loads song bodies.
class SongSummary extends Equatable {
  const new({
    required this.id,
    required this.title,
    this.artist,
    this.number,
    this.songbookTitle,
    this.songKey,
    this.favorite = false,
    this.hasChords = false,
    this.hasScore = false,
    this.firstLine,
    this.match,
  });

  final int id;
  final String title;
  final String? artist;
  final String? number;
  final String? songbookTitle;
  final String? songKey;
  final bool favorite;
  final bool hasChords;

  /// Read as sheet music.
  final bool hasScore;

  /// First words sung, to recognize the song by.
  final String? firstLine;

  /// Why it was found, when it comes from a search.
  final SearchMatch? match;

  /// The same for all the versions of a song: its title without what changes
  /// from a songbook to another, such as capitals, accents and signs.
  String get titleKey {
    final words = titleWords(title);
    return words.isEmpty ? title : words;
  }

  @override
  List<Object?> get props => [
    id,
    title,
    artist,
    number,
    songbookTitle,
    songKey,
    favorite,
    hasChords,
    hasScore,
    firstLine,
    match,
  ];
}
