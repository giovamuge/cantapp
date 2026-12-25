import 'package:equatable/equatable.dart';
import 'package:song_format/src/chord_detection.dart';
import 'package:song_format/src/song_document.dart';
import 'package:song_format/src/song_sections.dart';

/// A word of a ChordPro text, or the part of it from a chord on, and where it
/// is written: what the user touches to put a chord on it.
class SourceWord extends Equatable {
  const new({
    required this.start,
    required this.text,
    this.chord,
    this.joined = false,
  });

  /// Where it starts in the text, its chord included.
  final int start;

  /// Empty for a chord with no word under it.
  final String text;

  /// The chord as it is written, without brackets.
  final String? chord;

  /// Whether it goes on from the one before, with no space between.
  final bool joined;

  @override
  List<Object?> get props => [start, text, chord, joined];
}

/// A line of a ChordPro text: a [label] or [words], neither when it is blank.
class SourceLine extends Equatable {
  const new({this.label, this.words = const []});

  final String? label;
  final List<SourceWord> words;

  @override
  List<Object?> get props => [label, words];
}

final _piece = RegExp(
  r'(?:\[([^\]\n]{1,16})\])?((?:[^\s\[]|\[(?![^\]\n]{1,16}\]))*)',
);

/// The lines of a ChordPro text with the place of every word.
List<SourceLine> sourceLines(String body) {
  final lines = <SourceLine>[];
  var offset = 0;
  for (final line in body.split('\n')) {
    if (line.trimLeft().startsWith('{') || sectionLabel.hasMatch(line)) {
      switch (SongDocument.parse(line).lines) {
        case [CommentLine(:final text)]:
          lines.add(SourceLine(label: text));
        case [LyricLine()]:
          lines.add(SourceLine(words: _words(line, offset)));
        default: // Says something to the app, not to who sings.
      }
    } else {
      lines.add(SourceLine(words: _words(line, offset)));
    }
    offset += line.length + 1;
  }
  return lines;
}

List<SourceWord> _words(String line, int offset) => [
  for (final m in _piece.allMatches(line))
    if (m.end > m.start)
      SourceWord(
        start: offset + m.start,
        text: m.group(2)!,
        chord: m.group(1),
        joined: m.start > 0 && line[m.start - 1].trim().isNotEmpty,
      ),
];

/// [body] with [chord] on [word], in place of the one it had; without any when
/// [chord] is null.
String placeChord(String body, SourceWord word, String? chord) =>
    body.replaceRange(
      word.start,
      word.start + (word.chord == null ? 0 : word.chord!.length + 2),
      chord == null ? '' : '[$chord]',
    );

/// [body] with the chords written above the words moved into them; the very
/// same text when there are none.
String placeWrittenChords(String body) =>
    body.split('\n').any(isChordLine) ? chordsOverLyricsToChordPro(body) : body;
