/// Finds where every song of a book starts, and what it is called.
///
/// No two books write titles alike, but each one is true to itself: the way
/// that titles are written is learned from the book, from the strongest sign
/// it gives. In order: numbers that go up through the book, a look that comes
/// back at the start of every song, the name of the file.
library;

import 'dart:math' as math;

import 'package:song_format/song_format.dart';
import 'package:songbook_reader/songbook_reader.dart';

/// A title, from line `start` to `end` excluded.
typedef SongTitle = ({
  int start,
  int end,
  String text,
  String? number,
  String? artist,
});

final _lead = RegExp(
  r'''^\s*[.(]?(\d{1,4})\s*[.)\-–—:°\]]*\s*(?=[\p{L}'"“”«¡¿(…‘’])(\S.*)$''',
  unicode: true,
);
final _trail = RegExp(r'^\s*(\S.*?)\s{2,}[.\-–]?\s*(\d{1,4})\s*[.\-–]?\s*$');
final _letterLead = RegExp(r'^\s*([A-Z])\s?\)\s*(?=\S)');
final _pageNumber = RegExp(
  r'^\s*[-–—.]*\s*\d{1,4}\s*(?:/\s*\d+)?\s*[-–—.]*\s*$',
);
final _legal = RegExp(
  r'©|\(c\) ?\d{4}|copyright|all rights|tutti i diritti|https?://|www\.|@\w+\.\w',
  caseSensitive: false,
);
final _letter = RegExp(r'\p{L}', unicode: true);
final _hasLower = RegExp(r'\p{Ll}', unicode: true);
final _author = RegExp(
  r'^\s*(\(.*\)|(testo|musica|parole|t\.|m\.|t\. e m\.|di|autore|autori|text|'
  r'music|words|by|arr\.|letra|música|liturgia)(?=[\s:]).*)$',
  caseSensitive: false,
);

/// "Emilio Munda - Giulio Pretto": names of people.
final _people = RegExp(
  '^\\s*$_person(?:\\s*[-–,/&]\\s*$_person)+\\s*\$',
  unicode: true,
);
const _person = r"(?:\p{Lu}[\p{L}.’']*\s+){1,3}\p{Lu}[\p{L}.’']+";

/// Whether [text] says who wrote the song.
bool isAuthor(String text) =>
    // Titles are often in capitals, names of people seldom.
    !_isUpper(text) && (_author.hasMatch(text) || _people.hasMatch(text)) ||
    RegExp(r'^\s*\([^)]*\)\s*$').hasMatch(text);

/// The words of a line, without the chords above them.
String plainText(String text) =>
    text.replaceAll(RegExp(r'\[[^\]]*\]'), '').trimRight();

/// Drops page numbers, rights and running heads: lines that come back on many
/// pages, always at the top or at the bottom. Elsewhere, a repeated line is a
/// refrain; chords and labels like "Rit." repeat anywhere.
List<ExtractedLine> removeNoise(List<ExtractedLine> lines) {
  String keyOf(ExtractedLine l) =>
      l.text.trim().replaceAll(RegExp(r'\d+'), '#');

  final pages = <int, List<ExtractedLine>>{};
  for (final l in lines) {
    if (!l.isBlank) (pages[l.page] ??= []).add(l);
  }
  final edges = Set<ExtractedLine>.identity();
  final counts = <String, int>{};
  for (final page in pages.values) {
    final edge = {page.first, page.last};
    edges.addAll(edge);
    for (final key in edge.map(keyOf).toSet()) {
      counts[key] = (counts[key] ?? 0) + 1;
    }
  }
  bool isHeader(ExtractedLine l) =>
      pages.length >= 4 &&
      edges.contains(l) &&
      // A line that only changes its number counts the pages.
      counts[keyOf(l)]! >=
          math.max(keyOf(l).contains('#') ? 2 : 3, pages.length * 0.5) &&
      !isChordLine(l.text) &&
      !sectionLabel.hasMatch(l.text);

  final kept = [
    for (final l in lines)
      if (!_pageNumber.hasMatch(l.text) &&
          !_legal.hasMatch(l.text) &&
          !isHeader(l))
        l,
  ];
  // Covers, indexes and the names of the parts of the book are not songs.
  final byPage = <int, List<ExtractedLine>>{};
  for (final l in kept) {
    (byPage[l.page] ??= []).add(l);
  }
  final body = bodySize(kept);
  final skipped = {
    for (final MapEntry(key: page, value: lines) in byPage.entries)
      if (pages.length > 1 && (isIndex(lines) || isDivider(lines, body))) page,
  };
  return skipped.length == byPage.length
      ? kept
      : [
          for (final l in kept)
            if (!skipped.contains(l.page)) l,
        ];
}

/// The size most lines have.
double bodySize(List<ExtractedLine> lines) {
  final sizes = [
    for (final l in lines)
      if (!l.isBlank && l.size > 0 && !isChordLine(l.text)) l.size,
  ]..sort();
  return sizes.isEmpty ? 0 : sizes[sizes.length ~/ 2];
}

/// Many lines, nearly all with a number at one end, and no chords.
bool isIndex(List<ExtractedLine> lines) {
  final entries = lines.where((l) => !l.isBlank).toList();
  if (entries.length < 8) return false;
  if (entries.any((l) => l.text.contains('[') || isChordLine(l.text))) {
    return false;
  }
  final numbers = <int>[];
  var numbered = 0;
  for (final l in entries) {
    final lead = _lead.firstMatch(l.text);
    final trail = RegExp(r'\S[\s.…_]+(\d{1,4})\s*$').firstMatch(l.text);
    if (lead == null && trail == null) continue;
    numbered++;
    if (lead != null) numbers.add(int.parse(lead.group(1)!));
  }
  return numbered >= entries.length * 0.6 && numbered >= 8 ||
      numbered >= entries.length * 0.45 && numbers.toSet().length > 12;
}

/// A page with a few large words.
bool isDivider(List<ExtractedLine> lines, double body) {
  final written = lines.where((l) => !l.isBlank).toList();
  return body > 0 &&
      written.isNotEmpty &&
      written.length <= 6 &&
      written.every(
        (l) =>
            l.size > body * 1.4 &&
            !_lead.hasMatch(l.text) &&
            !_trail.hasMatch(l.text) &&
            !l.text.contains('['),
      ) &&
      written.fold(0, (sum, l) => sum + l.text.trim().length) < 80;
}

/// "INVoCHIAMO" too: on a photo some letters are the same, large or small.
bool _isUpper(String text) {
  final letters = _letter.allMatches(text).length;
  final alike = _alikeLetter.allMatches(text).length;
  return letters >= 3 &&
      alike * 5 <= letters &&
      !_hasLower.hasMatch(text.replaceAll(_alikeLetter, ''));
}

final _alikeLetter = RegExp('(?<=[A-Z])[cosuvwxz](?=[A-Z])');

/// A line that could be a title.
class _Candidate {
  factory of(List<ExtractedLine> lines, int index) {
    final line = lines[index];
    var text = plainText(line.text);
    int? number;
    var kind = 0;
    if (_lead.firstMatch(text) case final m?) {
      number = int.parse(m.group(1)!);
      text = m.group(2)!;
      kind = 1;
    } else if (_trail.firstMatch(text) case final m?) {
      number = int.parse(m.group(2)!);
      text = m.group(1)!;
      kind = 2;
    } else if (_letterLead.firstMatch(text) case final m?) {
      text = text.substring(m.end);
      kind = 3;
    }
    final previous = index == 0 ? null : lines[index - 1];
    return _Candidate._(
      index: index,
      line: line,
      text: text.trim(),
      number: number,
      kind: kind,
      firstOfPage: previous == null || previous.page != line.page,
      opens: previous == null || previous.isBlank || previous.page != line.page,
    );
  }

  new _({
    required this.index,
    required this.line,
    required this.text,
    required this.number,
    required this.kind,
    required this.opens,
    required this.firstOfPage,
  });

  final int index;
  final ExtractedLine line;

  /// Without its number.
  final String text;
  final int? number;

  /// Where the number is: 0 nowhere, 1 before, 2 after, 3 a letter before.
  final int kind;
  final bool opens;
  final bool firstOfPage;

  late final bool upper = _isUpper(
    text.replaceAll(RegExp(r'\([^)]*\)'), '').replaceFirst(line.aside, ''),
  );

  static bool shaped(String text) {
    final t = text.trim();
    return t.length >= 2 &&
        t.length <= 90 &&
        // Mostly words: a misread score gives "116).f.a 5".
        _letter.allMatches(t).length * 3 >= t.replaceAll(' ', '').length &&
        !text.contains('[') &&
        !isChordLine(text) &&
        !sectionLabel.hasMatch(t) &&
        inlineSectionLabel(t) == null &&
        !isAuthor(t);
  }
}

/// How a title looks next to the words of the songs.
typedef _Look = ({int size, bool bold, bool upper, int kind});

/// The titles of the book, in order. A file with [isScore] is sheet music for
/// the most part.
List<SongTitle> findTitles(
  List<ExtractedLine> lines, {
  required String fileName,
  bool isScore = false,
}) {
  final body = bodySize(lines);
  final written = lines.where((l) => !l.isBlank && !isChordLine(l.text));
  final boldBody = written.where((l) => l.bold).length > written.length * 0.5;
  final candidates = [
    for (var i = 0; i < lines.length; i++)
      if (!lines[i].isBlank &&
          // Words under the notes.
          !lines[i].isMusic &&
          _Candidate.shaped(lines[i].text))
        _Candidate.of(lines, i),
  ].where((c) => _Candidate.shaped(c.text)).toList();

  _Look lookOf(_Candidate c) => (
    size: body > 0 ? (c.line.size / body * 20).round() : 20,
    bold: c.line.bold,
    upper: c.upper,
    kind: c.kind,
  );
  bool larger(_Candidate c, [double times = 1.12]) =>
      body > 0 && c.line.size >= body * times;
  bool stands(_Candidate c) =>
      larger(c) || (c.line.bold && !boldBody) || c.upper;

  final pages = lines.map((l) => l.page).toSet().length;
  // A page may be set in its own size, a scan among printed ones.
  final sizes = <int, List<ExtractedLine>>{};
  for (final l in lines) {
    (sizes[l.page] ??= []).add(l);
  }
  final bodies = {
    for (final MapEntry(:key, :value) in sizes.entries) key: bodySize(value),
  };
  bool heads(_Candidate c) =>
      c.firstOfPage && c.line.size >= bodies[c.line.page]! * 1.25;
  var found = _numbered(candidates, stands);
  if (pages <= _shortFile && !_isProgramme(found)) {
    // A file that has the name of a song is that song, whatever numbers its
    // pages and verses have.
    final named = _namedAsFile(candidates, fileName);
    if (named != null) return [_titleOf(named, lines, body)];
    // On a score nothing tells a title from the rest.
    if (isScore || _isScore(lines)) return [_wholeFile(fileName)];
  }
  // "2) ALLELUIA: A) ... B) ...": the songs are inside the numbered parts,
  // which end the song before and have no words of their own.
  final lettered = [
    for (final c in candidates)
      if (c.kind == 3 && c.opens && stands(c)) c,
  ];
  if (lettered.length >= 3 && lettered.length > found.length) {
    found = [
      for (final c in candidates)
        if (found.contains(c) || lettered.contains(c)) c,
    ];
    return [for (final c in found) _titleOf(c, lines, body)];
  }
  if (found.length >= 2) {
    // Songs without a number, written like the others.
    final looks = <_Look, int>{};
    for (final c in found) {
      final look = lookOf(c);
      looks[look] = (looks[look] ?? 0) + 1;
    }
    bool like(_Candidate c) => looks.entries.any(
      (e) =>
          e.value >= found.length * 0.1 &&
          (e.key.size - lookOf(c).size).abs() <= 1 &&
          e.key.size >= 23 &&
          e.key.bold == c.line.bold,
    );
    // On a photo sizes are rough: a verse may seem as large as a title.
    bool verse(_Candidate c) =>
        c.line.scanned &&
        RegExp(r'^\p{Ll}|[,;]$', unicode: true).hasMatch(c.text);
    final numbered = found.toSet();
    found = [];
    for (final c in candidates) {
      // Large words right below a title are still its own.
      final words =
          found.isEmpty ||
          lines.getRange(found.last.index + 1, c.index).any((l) => !l.isBlank);
      if (numbered.contains(c) ||
          (words && c.opens && !verse(c) && larger(c, 1.15) && like(c)) ||
          (words && heads(c))) {
        found.add(c);
      }
    }
  } else {
    found = _byLook(candidates, lookOf, stands, larger, lines, pages: pages);
  }

  final result = <SongTitle>[];
  for (final c in found) {
    // The second line of the title before.
    if (result.isNotEmpty && c.index < result.last.end) continue;
    result.add(_titleOf(c, lines, body));
  }
  if (result.isEmpty) {
    result.add(_wholeFile(fileName));
  }
  return result;
}

/// "Ponte (segue)", at the top of the second page of a song.
final _goesOn = RegExp(
  r'\s*[(\-–—:]?\s*(?:segue|continua|cont(?:inued|\.)|sigue|suite|fortsetzung)'
  r'\s*\.*\)?\s*$',
  caseSensitive: false,
);

/// Whether [title] is only the song of [before] that goes on.
bool goesOn(SongTitle title, SongTitle before) {
  String key(String text) => text.toLowerCase().replaceAll(_goesOn, '').trim();
  final same = key(title.text) == key(before.text);
  return same &&
      (_goesOn.hasMatch(title.text) ||
          title.number != null && title.number == before.number);
}

/// Pages up to which a file may be a single song, printed large or as a score.
const _shortFile = 12;

/// The songs of a Mass on a few pages, in capitals and each with its own name:
/// not the numbered verses, or pages, of one song.
bool _isProgramme(List<_Candidate> numbered) =>
    numbered.length >= 3 &&
    numbered.every((c) => c.upper && !c.line.scanned) &&
    numbered.map((c) => c.text).toSet().length == numbered.length;

SongTitle _wholeFile(String fileName) =>
    (start: 0, end: 0, text: _fromFile(fileName), number: null, artist: null);

/// Sheet music: the words are cut in syllables under the notes.
bool _isScore(List<ExtractedLine> lines) {
  var letters = 0;
  var words = 0;
  for (final l in lines) {
    if (l.isBlank || isChordLine(l.text)) continue;
    for (final m in _run.allMatches(plainText(l.text))) {
      words++;
      letters += m.group(0)!.length;
    }
  }
  return words > 40 && letters / words < 3.1;
}

final _run = RegExp(r'\p{L}+', unicode: true);

/// The titles whose numbers go up from the start to the end of the book.
List<_Candidate> _numbered(
  List<_Candidate> candidates,
  bool Function(_Candidate) stands,
) {
  var best = const <_Candidate>[];
  for (final kind in const [1, 2]) {
    final some = [
      for (final c in candidates)
        if (c.kind == kind && (c.opens || stands(c)) && stands(c)) c,
    ];
    final up = _goingUp(some);
    if (up.length > best.length) best = up;
  }
  // Some pages of a book, photographed: each song starts on its own.
  final pages = {for (final c in candidates) c.line.page};
  final onTop = {
    for (final c in best)
      if (c.firstOfPage) c.line.page,
  };
  if (onTop.length >= 2 && onTop.length >= pages.length * 0.7) return best;
  if (best.length == 2) {
    // A leaflet, or one page of a book: both written large or in capitals.
    final [first, second] = best;
    return second.number == first.number! + 1 ? best : const [];
  }
  if (best.length < 2) return const [];
  // Most numbers follow one another, or they are dates and verses.
  var steps = 0;
  for (var i = 1; i < best.length; i++) {
    if (best[i].number! - best[i - 1].number! <= 5) steps++;
  }
  return steps >= (best.length - 1) * 0.5 ? best : const [];
}

/// The longest run of rising numbers; a book may start again from 1 for its
/// appendix.
List<_Candidate> _goingUp(List<_Candidate> candidates) {
  final n = candidates.length;
  final score = List<double>.filled(n, 0);
  final previous = List.filled(n, -1);
  for (var i = 0; i < n; i++) {
    final a = candidates[i].number!;
    score[i] = 1;
    for (var j = i - 1; j >= 0 && j >= i - 60; j--) {
      final step = a - candidates[j].number!;
      final gain = step == 1
          ? 1.0
          : step == 0
          ? 0.3
          : step > 1
          ? 1 - 0.02 * (step > 25 ? 25 : step)
          : a <= 2
          ? 0.1
          : -1.0;
      if (gain > 0 && score[j] + gain > score[i]) {
        score[i] = score[j] + gain;
        previous[i] = j;
      }
    }
  }
  if (n == 0) return const [];
  var at = 0;
  for (var i = 1; i < n; i++) {
    if (score[i] > score[at]) at = i;
  }
  final result = <_Candidate>[];
  while (at >= 0) {
    result.add(candidates[at]);
    at = previous[at];
  }
  return result.reversed.toList();
}

/// Without numbers: the look that comes back over the book, or the one title
/// of a single song.
List<_Candidate> _byLook(
  List<_Candidate> candidates,
  _Look Function(_Candidate) lookOf,
  bool Function(_Candidate) stands,
  bool Function(_Candidate, [double]) larger,
  List<ExtractedLine> lines, {
  required int pages,
}) {
  if (candidates.isEmpty) return const [];
  // Words, not only another title below.
  int wordsBelow(int i, List<_Candidate> group) {
    final next = i + 1 < group.length ? group[i + 1].index : lines.length;
    return lines
        .getRange(group[i].index + 1, next)
        .where((l) => !l.isBlank)
        .length;
  }

  final groups = <_Look, List<_Candidate>>{};
  for (final c in candidates) {
    if (!c.opens || !stands(c)) continue;
    final look = lookOf(c);
    (groups[(
              size: look.size >= 23 ? 99 : 20,
              // Large letters are enough of a sign.
              bold: look.size < 28 && look.bold,
              upper: look.size < 28 && look.upper,
              kind: look.kind == 3 ? 3 : 0,
            )] ??=
            [])
        .add(c);
  }
  List<_Candidate>? best;
  var bestScore = 0.0;
  for (final MapEntry(key: look, value: group) in groups.entries) {
    if (group.length < 2) continue;
    // On a scan sizes and capitals say little, on a score nothing.
    if (look.kind != 3 &&
        group.where((c) => c.line.scanned).length * 2 > group.length) {
      continue;
    }
    // Print in clearly larger letters, or a text with no sizes at all, says
    // enough by itself; capitals and bold may be verses.
    final clear = group.every(
      (c) => c.line.size == 0 ? c.upper : larger(c, 1.4),
    );
    final least = look.kind == 3
        ? 3
        : clear
        ? 1
        : 6;
    var full = 0;
    for (var i = 0; i < group.length; i++) {
      if (wordsBelow(i, group) >= least) full++;
    }
    // Verses in capitals or in bold come more than once a page and have
    // little below.
    if (full < group.length * (look.kind == 3 ? 0.6 : 0.8) ||
        group.length > pages * 4) {
      continue;
    }
    final score =
        (look.size == 99 ? 4.0 : 0) +
        (look.kind == 3 ? 3 : 0) +
        (look.bold ? 1 : 0) +
        (look.upper ? 1 : 0) +
        (group.length < pages ? group.length / pages : 1.0);
    if (score > bestScore) {
      bestScore = score;
      best = group;
    }
  }
  if (best != null && bestScore >= 2) {
    final look = lookOf(best.first);
    // The same sign without the same look: "C)QUELLI CHE AMANO TE".
    return [
      for (final c in candidates)
        if (best.contains(c) ||
            (look.kind == 3 && c.kind == 3 && c.opens && c.upper))
          c,
    ];
  }

  // One song: what stands out before its words.
  final head = candidates.where((c) => c.index < 8).toList();
  if (pages <= 4) {
    final outstanding = head.where(stands).toList();
    if (outstanding.isNotEmpty) {
      return [
        outstanding.reduce((a, b) => b.line.size > a.line.size * 1.1 ? b : a),
      ];
    }
    // A line on its own at the top.
    final first = candidates.first;
    final alone =
        first.index + 1 < lines.length && lines[first.index + 1].isBlank;
    return first.index == 0 && alone ? [first] : const [];
  }
  // Many pages and no sign: a song every page.
  return [
    for (final c in candidates)
      if (c.firstOfPage) c,
  ];
}

/// The line at the top that says what the file is called.
_Candidate? _namedAsFile(List<_Candidate> candidates, String fileName) {
  final name = _wordsIn(_fromFile(fileName));
  if (name.isEmpty) return null;
  _Candidate? best;
  var bestScore = 0.6;
  for (final c in candidates.where((c) => c.index < 14)) {
    final words = _wordsIn(c.text);
    if (words.isEmpty) continue;
    final common = words.where((w) => name.any((n) => _alike(w, n))).length;
    // "Credo", in the file "Credo - Verbum Panis".
    final part = common == words.length && c.index < 3 && c.opens;
    final score = part ? 1.0 : 2 * common / (words.length + name.length);
    if (score > bestScore) {
      best = c;
      bestScore = score;
    }
  }
  return best;
}

/// The same word, with one letter misread at most.
bool _alike(String a, String b) {
  if (a == b) return true;
  if (a.length < 4 || (a.length - b.length).abs() > 1) return false;
  var i = 0;
  while (i < a.length && i < b.length && a[i] == b[i]) {
    i++;
  }
  final longer = a.length > b.length ? a : b;
  final shorter = a.length > b.length ? b : a;
  return longer.substring(i + 1) ==
      shorter.substring(a.length == b.length ? i + 1 : i);
}

Set<String> _wordsIn(String text) => {
  for (final m in RegExp(
    r'[\p{L}\d]+',
    unicode: true,
  ).allMatches(text.toLowerCase()))
    if (m.group(0)!.length > 1) m.group(0)!,
};

/// "Con te camminerò (Sol)(1)" -> "Con te camminerò".
String _fromFile(String name) {
  final text = name
      .replaceAll(RegExp(r'\s*\([^)]*\)|\s*\d+$'), '')
      .replaceAll(RegExp('[_-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return text.isEmpty ? name : text;
}

SongTitle _titleOf(_Candidate c, List<ExtractedLine> lines, double body) {
  var text = c.text;
  String? artist;
  final aside = c.line.aside.trim();
  // "TRASFORMI IN GESÙ (G. Cento)", the author in light letters.
  if (aside.isNotEmpty &&
      text.length > aside.length + 1 &&
      _oneLine(text).endsWith(aside) &&
      _letter.hasMatch(aside) &&
      inlineSectionLabel(aside) == null &&
      !isChordLine(aside)) {
    text = _oneLine(text);
    text = text.substring(0, text.length - aside.length);
    // "Guariscimi   DO SOL": its chords, not who wrote it.
    if (!aside.split(RegExp(r'\s+')).every((w) => Chord.tryParse(w) != null)) {
      artist = aside.replaceAll(RegExp(r'^[(\s\-–]+|[)\s]+$'), '');
    }
  }
  // A long title goes on in the next line, written the same way.
  var end = c.index + 1;
  while (end < lines.length &&
      end - c.index < 3 &&
      body > 0 &&
      c.line.size > body * 1.15 &&
      (lines[end].size - c.line.size).abs() < c.line.size * 0.06 &&
      lines[end].bold == c.line.bold &&
      lines[end].page == c.line.page &&
      _Candidate.shaped(lines[end].text) &&
      !_lead.hasMatch(lines[end].text) &&
      _isUpper(plainText(lines[end].text)) == c.upper) {
    end++;
  }
  text = [
    text,
    for (final line in lines.getRange(c.index + 1, end)) line.text.trim(),
  ].join(' ');
  return (
    start: c.index,
    end: end,
    text: tidyTitle(text),
    number: c.number?.toString(),
    artist: artist == null || artist.isEmpty ? null : artist,
  );
}

String _oneLine(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Without frames, and not shouted: "- SANTO SANTO -" -> "Santo santo".
String tidyTitle(String title) {
  final text = _oneLine(title)
      // "9_Verbum panis": the place of its file.
      .replaceAll(RegExp(r'^\d+_+'), '')
      .replaceAll(RegExp(r'^[\-–—•*_.:\s]+|[\-–—•*_:\s]+$'), '')
      .replaceAll(RegExp(r'\s+(?=[,;:.!?])'), '')
      .replaceAll(
        RegExp(
          r"(?<=[bcdfglmnrstvz]['’])\s+(?=\p{L})",
          caseSensitive: false,
          unicode: true,
        ),
        '',
      );
  final main = text.replaceAll(RegExp(r'\([^)]*\)'), '');
  if (!_isUpper(main)) return text;
  final lower = text.toLowerCase();
  // Names keep their capital, and so does what is in brackets.
  return lower
      .replaceFirstMapped(
        RegExp(r'\p{L}', unicode: true),
        (m) => m.group(0)!.toUpperCase(),
      )
      .replaceAllMapped(
        RegExp(
          r'(?<=\()\p{L}|(?<![\p{L}])(?:dio|signore|signor|gesù|gesu|cristo|maria|'
          r'spirito|padre|figlio|agnello|cielo(?=\s+e)|francesco|damiano|jesús|señor|'
          r'jesus|lord|god|emmanuel|israele|sion|betlemme)(?![\p{L}])',
          unicode: true,
        ),
        (m) => m.group(0)![0].toUpperCase() + m.group(0)!.substring(1),
      );
}
