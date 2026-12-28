/// Rows of chords as songbooks write them: "Re La Sol", "|LAm SOL/SI|DO|",
/// "La- /7 Re", "(Fa#)", "Si-Sol LaRe", and with the slips of who read them
/// from a photo: "50L4", "FAZ+".
library;

import 'package:song_format/src/chord.dart';

/// A chord and the column where it is written.
typedef PlacedChord = ({int column, String name});

/// What can stand on a row of chords besides them: bars, repeats, rests.
final _neutral = RegExp(
  r'^(?:[|/\-–—_.,:;()\[\]%*]+|\(?[x×]\s?\d\)?|\(?\d\s?[x×vV]\.?\)?|'
  r'\(?\d|volte\)?|v\.?\)|bis|N\.?C\.?)$',
  caseSensitive: false,
);

final _piece = RegExp(r'[^\s|_]+');

/// "/7" after a chord: the same chord, with the seventh.
final _addition = RegExp(
  r'^/?(\d{1,2}[+\-]?|maj7|sus4)$',
  caseSensitive: false,
);

final _glued = RegExp(
  '(?:DO|RE|MI|FA|SOL|LA|SI|Do|Re|Mi|Fa|Sol|La|Si)'
  r'(?:#|b)?(?:maj|min|m|-)?\d{0,2}\+?',
);

/// The chords of [row], null when it is not a row of chords.
///
/// Note names are also words ("La mi si do"), so every piece must be a chord;
/// when they are all words too, they must stand apart like chords do, unless
/// they are [named]: "Intro: La Mi".
List<PlacedChord>? readChordLine(String row, {bool named = false}) {
  final line = _minorsJoined(row);
  final pieces = _piece.allMatches(line).toList();
  if (pieces.isEmpty) return null;
  final chords = <PlacedChord>[];
  final unread = <RegExpMatch>[];
  var plain = 0;
  var read = 0;

  void add(int column, String name) {
    chords.add((column: column, name: name));
    if (_isWord(name)) plain++;
  }

  for (final piece in pieces) {
    final text = piece.group(0)!;
    if (Chord.tryParse(text) != null) {
      add(piece.start, text);
      read++;
      continue;
    }
    final addition = _addition.firstMatch(text);
    if (addition != null && chords.isNotEmpty) {
      final last = chords.last.name.replaceAll(
        RegExp(r'/$|[/]?\d+[+\-]?$'),
        '',
      );
      final name = '$last${addition.group(1)}';
      if (Chord.tryParse(name) != null && text.startsWith('/')) {
        add(piece.start, name);
        continue;
      }
    }
    if (_neutral.hasMatch(text)) continue;
    final parts = _apart(text);
    if (parts == null) {
      unread.add(piece);
    } else {
      read++;
      for (final (at, name) in parts) {
        add(piece.start + at, name);
      }
    }
  }
  if (unread.isNotEmpty) {
    // Misread chords are forgiven among many that are clear.
    if (read < unread.length * 2) return null;
    for (final piece in unread) {
      final name = _corrected(piece.group(0)!);
      if (name == null) return null;
      add(piece.start, name);
    }
    chords.sort((a, b) => a.column.compareTo(b.column));
  }
  if (chords.isEmpty) return null;
  if (plain == chords.length && !named && !line.contains('|')) {
    final spaced = RegExp(r'\S\s{3,}\S').hasMatch(line);
    final aside =
        chords.length == 1 && line.trimLeft().length < line.length - 2;
    // "SOL RE LA": many notes and nothing else are no sentence.
    final many =
        chords.length >= 3 && chords.map((c) => c.name).toSet().length > 1;
    if (!spaced && !aside && !many) return null;
  }
  return chords;
}

/// "Re -   Fa # -" is "Re-   Fa#-", in the same columns; in "Re - La - Sol" the
/// dashes only stand in between.
String _minorsJoined(String line) {
  final row = line.replaceAllMapped(_qualityApart, _joined);
  final apart = RegExp('($_note)( ?[#♯♭b]| )?( ?-)(?=  |\$)');
  if (!apart.hasMatch(row)) return row.replaceAllMapped(_sharpApart, _joined);
  return row
      .replaceAllMapped(RegExp('($_note)( ?[#♯♭b])?( -)(?= |\$)'), _joined)
      .replaceAllMapped(_sharpApart, _joined);
}

final _sharpApart = RegExp('($_note)( [#♯])(-?)(?= |\$)');

/// "Do min", "Sol 7", "La 7 sus4", but not "Sol 2 volte".
final _qualityApart = RegExp(
  '(?<=^|\\s)(?:$_note|[A-H])[#♯b♭]?-?'
  r'(?: (?:min|m|maj7|dim|sus[24]|add9|[4679]))+(?= (?!volte|v\.|x)|$)',
);

/// The same chord without its spaces, as wide as before.
String _joined(Match m) => m[0]!.replaceAll(' ', '').padRight(m[0]!.length);

const _note = r'\b(?:DO|RE|MI|FA|SOL|LA|SI|Do|Re|Mi|Fa|Sol|La|Si)';

/// Names that are also words, or could be the start of a sentence.
bool _isWord(String name) => RegExp(
  r'^(?:do|re|mi|fa|sol|la|si|[aeAE])$',
  caseSensitive: false,
).hasMatch(name);

/// Chords inside a piece with bars or brackets around, or written together.
List<(int, String)>? _apart(String text) {
  final bare = text.replaceAll(RegExp(r'^[/(\[.,:]+|[/)\].,:]+$'), '');
  final offset = text.indexOf(bare);
  if (bare.isEmpty) return null;
  if (Chord.tryParse(bare) != null) return [(offset, bare)];
  final result = <(int, String)>[];
  for (final run in RegExp('[^/]+').allMatches(bare)) {
    final word = run.group(0)!;
    if (Chord.tryParse(word) != null) {
      result.add((offset + run.start, word));
      continue;
    }
    final glued = _glued.allMatches(word).toList();
    if (glued.map((m) => m.group(0)).join() != word) return null;
    for (final m in glued) {
      result.add((offset + run.start + m.start, m.group(0)!));
    }
  }
  return result.isEmpty ? null : result;
}

/// Letters and digits that look alike on a photo.
String? _corrected(String text) {
  final name = text
      .replaceAll(RegExp(r'^[/(\[.,:]+|[/)\].,:]+$'), '')
      .replaceFirst(RegExp(r'^[5$](?=[0O][lLI1])'), 'S')
      .replaceFirst(RegExp('^5(?=[Il1])'), 'S')
      .replaceAll('0', 'O')
      .replaceFirst(RegExp('^[I1l](?=(?:DO|RE|MI|FA|SOL|LA|SI)(?![A-Z]))'), '')
      .replaceFirst(RegExp(r'^SOLA$'), 'SOL4')
      .replaceFirst(RegExp(r'^DC$'), 'DO')
      .replaceAll(RegExp(r'(?<=\w)[Z?](?=\+|$)'), '7')
      .replaceFirst(RegExp('^(M|S|m|s)[l1|]'), 'MI')
      .replaceFirst(RegExp('^SO[I1]'), 'SOL')
      .replaceAll(RegExp('[ÉÈ]'), 'E')
      .replaceAll(RegExp('[ÀÁ]'), 'A')
      .replaceAll(RegExp('[~—–_]'), '-');
  final fixed = RegExp('^[Ss][l1|]').hasMatch(text)
      ? name.replaceFirst('MI', 'SI')
      : name;
  return Chord.tryParse(fixed) == null ? null : fixed;
}
