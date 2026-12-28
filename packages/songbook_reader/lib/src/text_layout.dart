/// Puts the words of a page back in reading order: rows, columns, paragraphs,
/// and the chords on the syllables they are written above. Works for PDF
/// letters and words read on a photo alike. Pure Dart.
library;

import 'package:song_format/song_format.dart'
    show Chord, isChordLine, nearestSyllable, readChordLine, sectionLabel;

import 'package:songbook_reader/src/page_columns.dart';
import 'package:songbook_reader/src/staves.dart';

/// A word with its box, y growing downwards.
class PositionedWord {
  const new(
    this.text,
    this.left,
    this.top,
    this.right,
    this.bottom, {
    this.bold = false,
    this.letters,
  });
  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;
  final bool bold;

  /// Where every letter starts, when it is known.
  final List<double>? letters;

  double get height => bottom - top;

  /// The letter at [x].
  int letterAt(double x) {
    if (x <= left) return 0;
    if (x >= right) return text.length;
    final starts = letters;
    if (starts == null) {
      return ((x - left) / (right - left) * text.length).round();
    }
    var best = 0;
    for (var i = 1; i < starts.length; i++) {
      if ((starts[i] - x).abs() < (starts[best] - x).abs()) best = i;
    }
    return best;
  }
}

class ExtractedLine {
  const new(
    this.text, {
    required this.page,
    this.size = 0,
    this.bold = false,
    this.aside = '',
    this.scanned = false,
    this.top = 0,
    this.bottom = 0,
    this.isMusic = false,
  });

  /// Text with leading spaces/columns preserved; chords in square brackets
  /// where they were written above the words.
  final String text;

  /// Typical glyph height, 0 when unknown (plain text files).
  final double size;

  /// Every word is in bold.
  final bool bold;

  /// The end of the line, already in [text], when it is written smaller or
  /// lighter than its start: the author next to a title.
  final String aside;

  /// Read on a picture: its size is approximate.
  final bool scanned;

  /// 1-based page number.
  final int page;

  /// Where it is on the page: parts of its height, 0 at the top.
  final double top;
  final double bottom;

  /// Written around a staff: words under the notes, chords above them.
  final bool isMusic;

  bool get isBlank => text.trim().isEmpty;

  /// The same line, with its letters as they are typed: joined ones, hidden
  /// hyphens and accents on their own come from how it was printed.
  ExtractedLine get wellWritten {
    if (!_printed.hasMatch(text)) return this;
    return ExtractedLine(
      _asTyped(text),
      page: page,
      size: size,
      bold: bold,
      aside: _asTyped(aside),
      scanned: scanned,
      top: top,
      bottom: bottom,
      isMusic: isMusic,
    );
  }
}

const _joined = {
  'ﬀ': 'ff', 'ﬁ': 'fi', 'ﬂ': 'fl', 'ﬃ': 'ffi', 'ﬄ': 'ffl', 'ﬅ': 'st', //
  'ﬆ': 'st', '\u00AD': '', '\u200B': '', '\uFEFF': '',
  'a\u0300': 'à', 'e\u0300': 'è', 'i\u0300': 'ì', 'o\u0300': 'ò',
  'u\u0300': 'ù', 'a\u0301': 'á', 'e\u0301': 'é', 'i\u0301': 'í',
  'o\u0301': 'ó', 'u\u0301': 'ú', 'E\u0300': 'È', 'A\u0300': 'À',
  'O\u0300': 'Ò', 'I\u0300': 'Ì', 'U\u0300': 'Ù', 'E\u0301': 'É',
  'n\u0303': 'ñ', 'a\u0308': 'ä', 'o\u0308': 'ö', 'u\u0308': 'ü',
  'a\u0302': 'â', 'e\u0302': 'ê', 'i\u0302': 'î', 'o\u0302': 'ô',
  'u\u0302': 'û', 'c\u0327': 'ç',
};
final _printed = RegExp(_joined.keys.join('|'));
String _asTyped(String text) =>
    text.replaceAllMapped(_printed, (m) => _joined[m[0]]!);

double median(List<double> values) {
  if (values.isEmpty) return 0;
  final sorted = [...values]..sort();
  return sorted[sorted.length ~/ 2];
}

/// Lays out the [words] of one page, or of two facing ones, [width] by
/// [height] and with this [look].
List<ExtractedLine> layoutPage(
  List<PositionedWord> words,
  int page, {
  bool scanned = false,
  double width = 0,
  double height = 1,
  PageLook look = const PageLook(),
}) {
  final ws = [
    for (final w in words)
      if (w.text.trim().isNotEmpty &&
          w.height > 0 &&
          // Notes are letters too, in the fonts that draw them.
          !look.isOnStaff((w.top + w.bottom) / 2 / height))
        w,
  ];
  final frame = (scanned: scanned, height: height, look: look);
  if (ws.isEmpty) return const [];
  if (width > height * 1.15) {
    if (spineOf(ws, width) case final spine?) {
      return [
        ..._layout(
          [
            for (final w in ws)
              if (w.right <= spine) w,
          ],
          page,
          frame,
        ),
        ExtractedLine('', page: page),
        ..._layout(
          [
            for (final w in ws)
              if (w.right > spine) w,
          ],
          page,
          frame,
        ),
      ];
    }
  }
  return _layout(ws, page, frame);
}

List<ExtractedLine> _layout(
  List<PositionedWord> words,
  int page,
  _Frame frame,
) {
  final lines = <ExtractedLine>[];
  for (final column in readingOrder(words)) {
    final next = _layoutColumn(column, page, frame);
    // A column may end in the middle of a verse, that goes on in the next.
    if (lines.isNotEmpty && RegExp(r'[.!?…)]\s*$').hasMatch(lines.last.text)) {
      lines.add(ExtractedLine('', page: page));
    }
    lines.addAll(next);
  }
  return lines;
}

/// Words on the same line, left to right.
List<List<PositionedWord>> rowsOf(List<PositionedWord> words) {
  final ws = [...words]..sort((a, b) => a.bottom.compareTo(b.bottom));
  final rows = <List<PositionedWord>>[];
  for (final w in ws) {
    List<PositionedWord>? row;
    // The last rows are enough: words come from top to bottom.
    for (final r in rows.reversed.take(3)) {
      final first = r.first;
      final overlap =
          (w.bottom < first.bottom ? w.bottom : first.bottom) -
          (w.top > first.top ? w.top : first.top);
      final smaller = w.height < first.height ? w.height : first.height;
      if (overlap > smaller * 0.5) {
        row = r;
        break;
      }
    }
    if (row == null) {
      rows.add([w]);
    } else {
      row.add(w);
    }
  }
  for (final row in rows) {
    row.sort((a, b) => a.left.compareTo(b.left));
  }
  return rows;
}

final _brackets = RegExp(r'\[([^\[\]]*)\]|[\[\]]');

typedef _Frame = ({bool scanned, double height, PageLook look});

List<ExtractedLine> _layoutColumn(
  List<PositionedWord> words,
  int page,
  _Frame frame,
) {
  final left = words.map((w) => w.left).reduce((a, b) => a < b ? a : b);
  final right = words.map((w) => w.right).reduce((a, b) => a > b ? a : b);
  final charWidth = median([
    for (final w in words) (w.right - w.left) / w.text.length,
  ]);
  final rows = _joinWrappedChords(
    [for (final row in rowsOf(words)) _Row.of(row, left, charWidth)],
    right - left,
    left,
    charWidth,
  );
  final breaks = _paragraphBreaks(rows);

  final lines = <ExtractedLine>[];
  for (var i = 0; i < rows.length; i++) {
    final row = rows[i];
    if (breaks.contains(i)) lines.add(ExtractedLine('', page: page));
    final below = i + 1 < rows.length ? rows[i + 1] : null;
    if (row.isChords &&
        below != null &&
        !below.isChords &&
        !breaks.contains(i + 1) &&
        !sectionLabel.hasMatch(below.text) &&
        below.top - row.bottom < below.height * 2.5) {
      lines.add(
        below.toLine(
          page,
          frame,
          text: _withChords(row, below, charWidth),
          top: row.top,
        ),
      );
      i++;
    } else {
      lines.add(row.toLine(page, frame));
    }
  }
  return lines;
}

class _Row {
  factory of(List<PositionedWord> words, double left, double charWidth) {
    final text = StringBuffer();
    final starts = <int>[];
    for (final w in words) {
      final column = charWidth > 0 ? ((w.left - left) / charWidth).round() : 0;
      final least = text.isEmpty ? 0 : text.length + 1;
      text.write(' ' * ((column < least ? least : column) - text.length));
      starts.add(text.length);
      // Square brackets are kept for chords.
      text.write(
        w.text.replaceAllMapped(
          _brackets,
          (m) => Chord.tryParse(m[1] ?? '') != null
              ? m[0]!
              : m[0]!.replaceAll('[', '(').replaceAll(']', ')'),
        ),
      );
    }
    return _Row._(words, text.toString(), starts);
  }

  new _(this.words, this.text, this._starts)
    : isChords = isChordLine(text),
      top = median([for (final w in words) w.top]),
      bottom = median([for (final w in words) w.bottom]),
      size = _sizeOf(words);

  final List<PositionedWord> words;
  final String text;

  /// Where every word starts in [text].
  final List<int> _starts;
  final bool isChords;
  final double top;
  final double bottom;
  final double size;
  double get height => bottom - top;

  /// The size of most of its letters.
  static double _sizeOf(List<PositionedWord> words) {
    final letters = <double>[];
    for (final w in words) {
      letters.addAll(List.filled(w.text.length, w.height));
    }
    return median(letters);
  }

  /// The word a column of [text] belongs to.
  PositionedWord wordAt(int column) {
    var i = 0;
    while (i + 1 < _starts.length && _starts[i + 1] <= column) {
      i++;
    }
    return words[i];
  }

  double xAt(int column) {
    final word = wordAt(column);
    final within = column - _starts[words.indexOf(word)];
    if (within <= 0) return word.left;
    return word.letters?.elementAtOrNull(within) ??
        word.left + (word.right - word.left) * within / word.text.length;
  }

  ExtractedLine toLine(int page, _Frame frame, {String? text, double? top}) {
    // How the line starts; what follows may be something else.
    final first = words.first;
    final body = words.indexWhere(
      (w) => w.text.contains(RegExp(r'\p{L}', unicode: true)),
    );
    final model = body < 0 ? first : words[body];
    var end = words.length;
    while (end > 1 &&
        (words[end - 1].height < model.height * 0.85 ||
            (model.bold && !words[end - 1].bold))) {
      end--;
    }
    return ExtractedLine(
      text ?? this.text,
      page: page,
      size: end > body ? _sizeOf(words.sublist(0, end)) : size,
      bold: words.sublist(0, end).every((w) => w.bold),
      scanned: frame.scanned,
      top: (top ?? this.top) / frame.height,
      bottom: bottom / frame.height,
      isMusic: frame.look.isMusic((this.top + bottom) / 2 / frame.height),
      aside: words.sublist(end).map((w) => w.text).join(' '),
    );
  }
}

/// A row of chords too long for the page goes on below: "SOL LA-" and then
/// "7", or "MI MI4".
List<_Row> _joinWrappedChords(
  List<_Row> rows,
  double width,
  double left,
  double charWidth,
) {
  final result = <_Row>[];
  for (final row in rows) {
    final previous = result.lastOrNull;
    if (previous != null && previous.isChords && row.words.length <= 2) {
      final last = previous.words.last;
      final wide = last.right - left > width * 0.7;
      final near = row.top - previous.bottom < row.height * 1.5;
      final tail = row.words.length == 1 ? row.words.first.text : '';
      if (near && RegExp(r'^[\d+\-/#b]{1,3}$').hasMatch(tail)) {
        result.last = _Row.of(
          [
            ...previous.words.take(previous.words.length - 1),
            PositionedWord(
              last.text + tail,
              last.left,
              last.top,
              last.right + charWidth,
              last.bottom,
              bold: last.bold,
            ),
          ],
          left,
          charWidth,
        );
        continue;
      }
      if (near &&
          wide &&
          row.isChords &&
          row.words.first.left < left + width * 0.2) {
        var x = last.right + charWidth;
        result.last = _Row.of(
          [
            ...previous.words,
            for (final w in row.words)
              PositionedWord(
                w.text,
                x += charWidth,
                last.top,
                x += w.right - w.left,
                last.bottom,
                bold: w.bold,
              ),
          ],
          left,
          charWidth,
        );
        continue;
      }
    }
    result.add(row);
  }
  return result;
}

/// The words of [lyrics] with the chords above them, each where it is written.
String _withChords(_Row chords, _Row lyrics, double charWidth) {
  final placed = <(int, String)>[];
  for (final (:column, :name) in readChordLine(chords.text)!) {
    final x = chords.xAt(column);
    var at = lyrics.text.length;
    var past = true;
    for (final (i, w) in lyrics.words.indexed) {
      if (x >= w.right + charWidth * 0.3) continue;
      past = false;
      var letter = w.letterAt(x);
      // Near the end of a word it is over the next one.
      if (letter < w.text.length) letter = nearestSyllable(w.text, letter);
      if (letter >= w.text.length && i + 1 < lyrics.words.length) {
        at = lyrics._starts[i + 1];
      } else {
        at = lyrics._starts[i] + letter;
      }
      break;
    }
    placed.add((past ? -1 : at, name));
  }
  final buffer = StringBuffer();
  var cursor = 0;
  for (final (at, name) in placed) {
    if (at < 0) {
      if (cursor < lyrics.text.length) {
        buffer.write(lyrics.text.substring(cursor));
      }
      cursor = lyrics.text.length;
      buffer.write(' [$name]');
      continue;
    }
    if (at > cursor) {
      buffer.write(lyrics.text.substring(cursor, at));
      cursor = at;
    }
    buffer.write('[$name]');
  }
  if (cursor < lyrics.text.length) {
    buffer.write(lyrics.text.substring(cursor));
  }
  return buffer.toString();
}

/// The rows that start a paragraph. How far apart the lines of a verse are
/// changes from book to book: it is learned from the page. The step to a row
/// of chords is learned apart, and between chords and their words there is
/// never a break.
Set<int> _paragraphBreaks(List<_Row> rows) {
  final body = median([
    for (final row in rows)
      if (!row.isChords) row.size,
  ]);
  bool regular(_Row row) => row.isChords || row.size <= body * 1.2;
  double step(int i) => rows[i].bottom - rows[i - 1].bottom;
  bool measured(int i) =>
      !rows[i - 1].isChords && regular(rows[i - 1]) && regular(rows[i]);

  /// Lines of a verse are more than the breaks between verses: the usual step
  /// is among the shortest.
  double? usual({required bool toChords}) {
    final steps = [
      for (var i = 1; i < rows.length; i++)
        if (measured(i) && rows[i].isChords == toChords) step(i),
    ]..sort();
    return steps.length < 3 ? null : steps[(steps.length - 1) * 3 ~/ 10];
  }

  final toWords = usual(toChords: false);
  final toChords = usual(toChords: true);
  return {
    for (var i = 1; i < rows.length; i++)
      if (!(rows[i - 1].isChords && !rows[i].isChords))
        if (switch (measured(i)
            ? (rows[i].isChords ? toChords : toWords)
            : null) {
          final usual? => step(i) > usual * 1.3,
          // Too little to learn from.
          null => rows[i].top - rows[i - 1].bottom > rows[i].height * 1.6,
        })
          i,
  };
}

/// Merges single glyphs into words: a new word starts at a space or at a
/// gap close to the width of a space.
List<PositionedWord> glyphsToWords(List<PositionedWord> glyphs) {
  final words = <PositionedWord>[];
  var word = <PositionedWord>[];

  void flush() {
    if (word.isEmpty) return;
    words.add(
      PositionedWord(
        _oneAlphabet(word.map((g) => g.text).join()),
        word.first.left,
        word.map((g) => g.top).reduce((a, b) => a < b ? a : b),
        word.map((g) => g.right).reduce((a, b) => a > b ? a : b),
        word.map((g) => g.bottom).reduce((a, b) => a > b ? a : b),
        bold: word.where((g) => g.bold).length * 2 > word.length,
        letters: [
          for (final g in word)
            for (var i = 0; i < g.text.length; i++) g.left,
        ],
      ),
    );
    word = [];
  }

  for (final g in glyphs) {
    if (g.text.trim().isEmpty) {
      flush();
      continue;
    }
    if (word.isNotEmpty) {
      // Same line: the boxes overlap vertically. Same word: the gap is below
      // a space (PDFium also emits explicit spaces, this is only a fallback),
      // measured against the font size (cap height ≈ 0.7 em).
      final last = word.last;
      final em = (last.height > g.height ? last.height : g.height) / 0.7;
      final gap = g.left - last.right;
      if (!(g.top < last.bottom &&
          g.bottom > last.top &&
          gap < em * 0.25 &&
          gap > -em)) {
        flush();
      }
    }
    word.add(g);
  }
  flush();
  return words;
}

const _lookAlikes = {
  'а': 'a', 'А': 'A', 'ь': 'b', 'Ь': 'b', 'В': 'B', 'в': 'b', 'с': 'c', //
  'С': 'C', 'е': 'e', 'Е': 'E', 'Н': 'H', 'і': 'i', 'І': 'I', 'К': 'K',
  'к': 'k', 'М': 'M', 'м': 'm', 'о': 'o', 'О': 'O', 'р': 'p', 'Р': 'P',
  'Т': 'T', 'т': 't', 'у': 'y', 'х': 'x', 'Х': 'X', 'ο': 'o', 'Ο': 'O',
  'α': 'a', 'Α': 'A', 'ι': 'i', 'Χ': 'X', 'ρ': 'p', 'ε': 'e',
};

/// What the eye took for another alphabet, in ours: "Miь" is "Mib". Letters
/// that look like none of ours are dropped.
String latin(String text) =>
    text.replaceAllMapped(_foreign, (m) => _lookAlikes[m[0]] ?? '');

final _foreign = RegExp(
  r'[\p{Script=Cyrillic}\p{Script=Greek}]',
  unicode: true,
);

/// "Siь", a flat drawn with a letter of another alphabet among ours. A word
/// all in that alphabet is left as it is.
String _oneAlphabet(String word) =>
    RegExp('[A-Za-z]').hasMatch(word) && _foreign.hasMatch(word)
    ? word.replaceAllMapped(_foreign, (m) => _lookAlikes[m[0]] ?? m[0]!)
    : word;

/// Signs that only their own font can draw, such as notes: they mean nothing
/// as text.
final ownSigns = RegExp(
  r'[\u{E000}-\u{F8FF}\u{1D100}-\u{1D1FF}]',
  unicode: true,
);
