/// Turns plain text with "chords over lyrics" (as found in PDF songbooks and
/// OCR output) into ChordPro with inline chords.
library;

import 'package:song_format/src/chord_line.dart';
import 'package:song_format/src/song_sections.dart';

/// Whether [line] consists only of chords (and bars, repeats...).
bool isChordLine(String line) => readChordLine(line) != null;

/// Converts chord-over-lyric text to ChordPro. Chord columns are kept, so the
/// input must preserve horizontal spacing (see the layout reconstruction in
/// the importers). Lines already in ChordPro pass through unchanged.
String chordsOverLyricsToChordPro(String text) {
  final lines = text
      .replaceAll('\r\n', '\n')
      .replaceAll('\t', '    ')
      .split('\n');
  final out = <String>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (!isChordLine(line)) {
      // "Intro: Do Sol Lam": a name, then a row of chords.
      final label = inlineSectionLabel(line) ?? _anyLabel(line);
      final chords = label == null
          ? null
          : readChordLine(line.substring(label.end), named: true);
      if (label != null && chords != null) {
        out
          ..add('{c: ${label.label}}')
          ..add(_alone(line, chords));
      } else {
        out.add(_labelOrLine(line));
      }
      continue;
    }
    final next = i + 1 < lines.length ? lines[i + 1] : null;
    if (next != null &&
        next.trim().isNotEmpty &&
        !isChordLine(next) &&
        !sectionLabel.hasMatch(next)) {
      out.add(_merge(line, next));
      i++;
    } else {
      // Chord-only line (intro, interlude).
      out.add(_alone(line, readChordLine(line)!));
    }
  }
  return out.map(_tidy).join('\n');
}

/// Column layout from PDFs and OCR leaves uneven gaps between words; once
/// chords are inline the spacing carries no meaning.
String _tidy(String line) =>
    line.startsWith('{') ? line : line.trim().replaceAll(RegExp(' {2,}'), ' ');

/// "Assolo:", whatever stands before a colon.
({String label, int end})? _anyLabel(String line) {
  final m = RegExp(
    r'^\s*(\p{L}[\p{L}\d ]{1,20}):\s*(?=\S)',
    unicode: true,
  ).firstMatch(line);
  return m == null ? null : (label: m.group(1)!, end: m.end);
}

String _labelOrLine(String line) {
  final m = sectionLabel.firstMatch(line);
  if (m == null) return line.trimRight();
  return '{c: ${cleanLabel(line)}}';
}

/// Inserts each chord of [chordLine] into [lyric] at the same column.
String _merge(String chordLine, String lyric) =>
    _place(readChordLine(chordLine) ?? const [], lyric);

final _repeat = RegExp(
  r'\(?(?:[x×]\s?\d|\d\s?(?:[x×]|v\.?|volte))\)?\s*$',
  caseSensitive: false,
);

/// Chords with no words below, and how many times they are played.
String _alone(String line, List<PlacedChord> chords) =>
    '${_place(chords, '')} ${_repeat.stringMatch(line) ?? ''}'.trimRight();

String _place(List<PlacedChord> placed, String lyric) {
  final buffer = StringBuffer();
  var cursor = 0;
  final base = lyric.trimRight();
  for (final (column: rawCol, name: chord) in placed) {
    final col = _snapToWord(base, rawCol);
    if (col <= base.length) {
      if (col > cursor) buffer.write(base.substring(cursor, col));
      cursor = col;
    } else {
      // Past the end of the lyric: flush it, then separate chords by a space.
      if (cursor < base.length) buffer.write(base.substring(cursor));
      cursor = base.length;
      if (buffer.isNotEmpty) buffer.write(' ');
    }
    buffer.write('[$chord]');
  }
  if (cursor < base.length) buffer.write(base.substring(cursor));
  return buffer.toString().trimRight();
}

/// Layout reconstruction is accurate to about one column: a chord falling on
/// the space before a word, or on its second letter, belongs to its start.
int _snapToWord(String line, int col) {
  bool isSpace(int i) => i < 0 || i >= line.length || line[i] == ' ';
  if (col < line.length && isSpace(col) && !isSpace(col + 1)) return col + 1;
  if (col > 0 &&
      col < line.length &&
      !isSpace(col) &&
      !isSpace(col - 1) &&
      isSpace(col - 2)) {
    return col - 1;
  }
  return col;
}
