/// From the lines below a title to the words of the song in ChordPro.
library;

import 'package:import_repository/src/song_titles.dart';
import 'package:song_format/song_format.dart';
import 'package:songbook_reader/songbook_reader.dart';

final _word = RegExp(r"[\p{L}'’]+", unicode: true);

const _chords = r'(?:\[[^\]]*\]\s*)*';

/// "…per me.   RIT", also with chords around: the chorus comes back after the
/// verse.
final _reminder = RegExp(
  '^(.*?\\S)\\s*($_chords)(?<=[\\s\\].!?…])'
  r'([(\[]?\s*(?:rit|ritornello|refrain|chorus|estribillo)\s*[.)\]:…]*)\s*'
  '($_chords)\$',
  caseSensitive: false,
);

/// "l’ avevo": the elision belongs to the word.
final _elision = RegExp(
  r"(?<=[bcdfglmnrstvz]['’])\s+(?=\[|\p{L})",
  caseSensitive: false,
  unicode: true,
);

/// Every word written in the book, to tell "mi - a" from "Dio - Padre".
Set<String> wordsOf(List<ExtractedLine> lines) => {
  for (final l in lines)
    for (final m in _word.allMatches(plainText(l.text)))
      m.group(0)!.toLowerCase(),
};

/// The author and the key, when they are written under the title, and the
/// words.
({String? artist, String? key, String body}) songBody(
  List<ExtractedLine> content, {
  required Set<String> words,
}) {
  final lines = content.toList();
  String? artist;
  final first = lines.indexWhere((l) => !l.isBlank);
  if (first >= 0 && isAuthor(plainText(lines[first].text))) {
    artist = lines
        .removeAt(first)
        .text
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^\(|\)$'), '');
  }
  final marked = _markChorus(_turnPages(lines));
  final key = _takeNotes(marked);
  _chordsInWords(marked);
  _chordsAside(marked);
  final text = chordsOverLyricsToChordPro(
    [
      for (final line in marked)
        ..._withReminder(_joinSyllables(line, words).replaceAll(_elision, '')),
    ].join('\n'),
  );
  return (artist: artist, key: key, body: _inEnglish(text.trim()));
}

final _keyNote = RegExp(
  r'^\s*(?:tonalit[àa]|tono|key|tonart|tonalidad)\s*[:=]\s*(\S+)\s*$',
  caseSensitive: false,
);

/// "Capo 2", "Tempo: 4/4": for who plays, not to be sung.
final _note = RegExp(
  r'^\s*(?:capo(?:tasto|traste|dastre)?|tempo|bpm|ritmo|rhythm)\s*'
  r'(?:[:=]\s*\S|(?=\d|[IVX]+\b)).{0,30}$',
  caseSensitive: false,
);

/// Makes notes of the lines under the title that are for who plays. Returns
/// the key, when one of them says it.
String? _takeNotes(List<String> lines) {
  String? key;
  var written = 0;
  for (var i = 0; i < lines.length && written < 6; i++) {
    if (lines[i].trim().isEmpty) continue;
    written++;
    final chord = Chord.tryParse(_keyNote.firstMatch(lines[i])?.group(1) ?? '');
    if (chord != null) {
      key = _nameOf(chord);
    } else if (!_note.hasMatch(lines[i])) {
      continue;
    }
    lines[i] = '{c: ${lines[i].trim().replaceAll(RegExp(r'\s+'), ' ')}}';
  }
  return key;
}

String _nameOf(Chord chord) {
  final name = Chord.noteName(
    chord.root,
    Notation.english,
    preferFlats: Chord.preferFlatsFor(chord.root, minor: chord.isMinor),
  );
  return chord.isMinor ? '${name}m' : name;
}

final _inBrackets = RegExp(r'\(([^()\s]{1,12})\)');

/// "(Do)Cammino sulla (Sol)strada": the chords stand in the words. Once could
/// be an echo, "(la)"; many different ones are chords.
void _chordsInWords(List<String> lines) {
  final found = [
    for (final line in lines)
      if (!line.startsWith('{') && !isChordLine(line))
        for (final m in _inBrackets.allMatches(line))
          if (Chord.tryParse(m[1]!) != null) m[1]!,
  ];
  if (found.length < 3 || found.toSet().length < 2) return;
  for (final (i, line) in lines.indexed) {
    if (line.startsWith('{') || isChordLine(line)) continue;
    lines[i] = line.replaceAllMapped(
      _inBrackets,
      (m) => Chord.tryParse(m[1]!) == null ? m[0]! : '[${m[1]}]',
    );
  }
}

final _aside = RegExp(r'^(\s*\S+ .*?\S)\s{3,}(\S.*)$');

/// The chords of every line written at its right: nothing says on which words
/// they fall, so they stay after them.
void _chordsAside(List<String> lines) {
  final found = <int, String>{};
  for (final (i, line) in lines.indexed) {
    if (line.startsWith('{') || line.contains('[') || isChordLine(line)) {
      continue;
    }
    final m = _aside.firstMatch(line);
    final chords = m == null ? null : readChordLine(m[2]!, named: true);
    if (chords == null || readChordLine(m![1]!.split(' ').last) != null) {
      continue;
    }
    found[i] = '${m[1]} ${chords.map((c) => '[${c.name}]').join(' ')}';
  }
  if (found.length < 3) return;
  found.forEach((i, line) => lines[i] = line);
}

final _germanRoot = RegExp(r'(?<=[\[/])([BH])(?=[^\[\]]*\])(?![b♭])');

/// In German H is the note called B elsewhere, and B is a B flat.
String _inEnglish(String body) {
  if (!RegExp(r'\[(?:[^\]]*/)?H[^\]]*\]').hasMatch(body)) return body;
  return body.replaceAllMapped(_germanRoot, (m) => m[1] == 'H' ? 'B' : 'Bb');
}

/// A verse that ends with the page: the next one is another verse.
List<ExtractedLine> _turnPages(List<ExtractedLine> lines) => [
  for (final (i, line) in lines.indexed) ...[
    if (i > 0 &&
        lines[i - 1].page != line.page &&
        !lines[i - 1].isBlank &&
        RegExp(r'[.!?)…]\s*$').hasMatch(plainText(lines[i - 1].text)))
      ExtractedLine('', page: line.page),
    line,
  ],
];

/// "…così:   RIT." is a line and a call for the chorus.
List<String> _withReminder(String line) {
  final m = line.startsWith('{') ? null : _reminder.firstMatch(line);
  if (m == null || isChordLine(m.group(1)!)) return [line];
  return [
    '${m.group(1)} ${m.group(2)}${m.group(4)}',
    '{chorus: ${m.group(3)!.replaceAll(RegExp(r'[(\[)\]:]'), '').trim()}}',
  ];
}

/// Puts back together the syllables spread under the notes: "Spiri  -  to".
/// Two whole words with a dash in between are left alone.
String _joinSyllables(String line, Set<String> words) {
  if (!line.contains(RegExp('[-–_]'))) return line;
  return line.replaceAllMapped(
    RegExp(
      r"(\p{L}+)((?:\[[^\]]*\]|\s)*[-–_]+(?:\[[^\]]*\]|\s|[-–_])*)(?=(\p{Ll}[\p{L}'’]*))",
      unicode: true,
    ),
    (m) {
      final before = m.group(1)!;
      final gap = m.group(2)!;
      final after = m.group(3)!;
      final spaced = gap.contains(RegExp(r'\s'));
      final whole = '$before$after'.toLowerCase();
      final apart =
          words.contains(before.toLowerCase()) &&
          words.contains(after.toLowerCase());
      final join =
          words.contains(whole) ||
          !apart ||
          (spaced && after.length <= 2 && !_small.contains(after));
      if (!join) return m.group(0)!;
      final chords = RegExp(r'\[[^\]]*\]').allMatches(gap).map((c) => c[0]);
      return '$before${chords.join()}';
    },
  );
}

const _small = {
  'e',
  'è',
  'o',
  'tu',
  'di',
  'la',
  'il',
  'lo',
  'le',
  'in',
  'io',
  'mi',
  'ti',
  'ci',
  'si',
  'se',
};

typedef _Stanza = ({int from, int to});

/// Marks the chorus where only its look tells it: in bold among light verses,
/// or set back from the margin. A song that names its parts is left alone.
List<String> _markChorus(List<ExtractedLine> lines) {
  final text = _dedent([for (final l in lines) l.text]);
  bool named(String l) =>
      sectionLabel.hasMatch(l) ||
      RegExp(
        r'^\s*[\[(]?(?:rit|ritornello|chorus|refrain|estribillo)\b\s*[.:)]',
        caseSensitive: false,
      ).hasMatch(plainText(l));
  final stanzas = <_Stanza>[];
  int? start;
  for (var i = 0; i <= lines.length; i++) {
    final blank = i == lines.length || lines[i].isBlank;
    if (!blank) start ??= i;
    if (blank && start != null) {
      stanzas.add((from: start, to: i));
      start = null;
    }
  }

  // "Rit." alone only says when it comes back: the look says which one it is.
  final heads = stanzas.any((s) => s.to - s.from > 1 && named(text[s.from]));
  if (heads) return text;
  final chorus = _inBold(lines, stanzas) ?? _setBack(text, stanzas);
  if (chorus == null) return text;
  return [
    for (final (i, line) in text.indexed) ...[
      if (chorus.any((s) => s.from == i)) '{soc}',
      line,
      if (chorus.any((s) => s.to == i + 1)) '{eoc}',
    ],
  ];
}

List<_Stanza>? _inBold(List<ExtractedLine> lines, List<_Stanza> stanzas) {
  final bold = <_Stanza>[];
  var light = 0;
  for (final s in stanzas) {
    final sung = [
      for (final l in lines.getRange(s.from, s.to))
        if (!isChordLine(l.text) && plainText(l.text).trim().length > 3) l,
    ];
    if (sung.isEmpty) continue;
    if (sung.every((l) => l.bold)) {
      // "Intro: Re La" in bold is no chorus.
      if (inlineSectionLabel(sung.first.text) == null) bold.add(s);
    } else if (sung.every((l) => !l.bold)) {
      light++;
    }
  }
  return bold.isEmpty || light == 0 || bold.length > light + 2 ? null : bold;
}

List<_Stanza>? _setBack(List<String> lines, List<_Stanza> stanzas) {
  int indentOf(String l) => l.length - l.trimLeft().length;
  final back = <_Stanza>[];
  var margin = 0;
  for (final s in stanzas) {
    final indents = [
      for (final l in lines.getRange(s.from, s.to))
        if (!isChordLine(l) && !sectionLabel.hasMatch(l)) indentOf(l),
    ];
    if (indents.isEmpty) continue;
    if (indents.every((i) => i <= 1)) {
      margin++;
    } else if (indents.length > 1 &&
        indents.every((i) => i >= 3 && (i - indents.first).abs() <= 1)) {
      back.add(s);
    } else {
      return null;
    }
  }
  return back.isEmpty || back.length > margin ? null : back;
}

/// Removes the indentation shared by all non-blank lines.
List<String> _dedent(List<String> lines) {
  final indents = [
    for (final l in lines)
      if (l.trim().isNotEmpty) l.length - l.trimLeft().length,
  ];
  if (indents.isEmpty) return lines;
  final indent = indents.reduce((a, b) => a < b ? a : b);
  return [
    for (final l in lines)
      if (l.length >= indent) l.substring(indent) else l.trimLeft(),
  ];
}
