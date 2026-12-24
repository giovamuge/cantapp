/// The parts of a song: which lines are the chorus, a verse, the bridge.
/// Songbooks say it in many ways, or let the eye understand it.
library;

/// A part of a song.
enum SongSection {
  verse,
  chorus,
  bridge,

  /// Intro, coda, a voice: it has a name and nothing else sets it apart.
  other,
}

const Map<SongSection, String> _names = {
  SongSection.chorus: r'rit|ritornello|chorus|refrain|refr|ref|estribillo|kehrvers|r(?=\s*[.:)/])',
  SongSection.verse: 'strofa|str|verse|stanza|estrofa|couplet|strophe|vers',
  SongSection.bridge: 'bridge|ponte|puente|pont|brücke',
  SongSection.other:
      r'pre[\s\-]?(?:chorus|ritornello|rit|refrain)|intro|introduzione|'
      'finale|coda|outro|inciso|special|interludio|interlude|zwischenspiel',
};

/// Who sings or plays: labels only when alone on their line.
const _voices =
    'antifona|ant|solista|tutti|assemblea|coro|solo|strumentale|instrumental';

final String _anyName = _names.values.join('|');

/// A line that only names a section, such as "Rit.", "RITORNELLO:",
/// "Strofa 2", "Chorus" in brackets, "Rit. (x2)".
final sectionLabel = RegExp(
  '^\\s*[\\[(<]?\\s*($_anyName|$_voices)(?![\\p{L}\\p{N}])'
  r'(?:[\s\d.:)(\]>x×/\-]|volte|bis)*$',
  caseSensitive: false,
  unicode: true,
);

/// A name written on the same line as the words: "Rit. Alleluia". It takes a
/// sign after the name, or "Ritornello" could be a word of the song.
final _inlineLabel = RegExp(
  '^\\s*[\\[(<]?\\s*(($_anyName)\\s*\\d{0,2})\\s*[.:)\\]>/]+\\s*(?=\\S)',
  caseSensitive: false,
  unicode: true,
);

/// "RIT Alleluia": in capitals it needs no sign.
final _capitalLabel = RegExp(r'^\s*((RIT))\s+(?=\S)');

final _numberedVerse = RegExp(r'^\s*\d{1,2}\s*[.):\-–]\s*\p{L}', unicode: true);

/// What [label] names, null when it is not the name of a section.
SongSection? sectionOf(String label) {
  // Without its sign, as it is shown.
  if (label.trim().toLowerCase() == 'r') return SongSection.chorus;
  final name = sectionLabel.firstMatch(label)?.group(1);
  return name == null ? null : _sectionNamed(name);
}

SongSection _sectionNamed(String name) {
  for (final MapEntry(:key, :value) in _names.entries) {
    // The dot stands for the sign that a lone "R" needs.
    if (RegExp(
      '^(?:$value)(?:\\.\$|\$)',
      caseSensitive: false,
      unicode: true,
    ).hasMatch(name.toLowerCase() == 'r' ? 'r.' : name)) {
      return key;
    }
  }
  return SongSection.other;
}

/// The name at the start of a line of words, and where the words begin.
({String label, int end})? inlineSectionLabel(String line) {
  final m = _inlineLabel.firstMatch(line) ?? _capitalLabel.firstMatch(line);
  if (m == null) return null;
  final name = m.group(1)!.trim();
  // The dot of an abbreviation stays.
  final dot = line.startsWith('.', line.indexOf(name) + name.length);
  return (label: dot ? '$name.' : name, end: m.end);
}

/// A label without the brackets some sites put around it, nor its colon.
String cleanLabel(String label) =>
    label.trim().replaceAll(RegExp(r'^[\[<]\s*|\s*[\]>:]+$'), '');

/// A group of lines with no space between: its text, one string for every line
/// of words, and the section the source gives it, if any.
typedef Stanza = ({List<String> text, SongSection? section});

final _notLetters = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final _letter = RegExp(r'\p{L}', unicode: true);

/// The section of every stanza: the one that is written, or the one that can
/// be told from the others. Null where nothing says it: better no name than a
/// wrong one.
List<SongSection?> recognizeSections(List<Stanza> stanzas) {
  final keys = [
    for (final s in stanzas)
      s.text.join(' ').toLowerCase().replaceAll(_notLetters, ' ').trim(),
  ];
  final sections = [
    for (final s in stanzas)
      s.section ??
          (s.text.isNotEmpty && _numberedVerse.hasMatch(s.text.first)
              ? SongSection.verse
              : null),
  ];
  final open = [
    for (final (i, section) in sections.indexed)
      if (section == null && keys[i].isNotEmpty) i,
  ];

  // A chorus known by name comes back without it.
  final known = {
    for (final (i, section) in sections.indexed)
      if (section == SongSection.chorus && keys[i].isNotEmpty) keys[i],
  };
  final chorus = known.isNotEmpty
      ? known
      : _repeated(open, keys) ??
            _capitals(open, stanzas, keys) ??
            _amongNumbered(open, sections, keys);
  for (final i in open) {
    if (chorus?.contains(keys[i]) ?? false) sections[i] = SongSection.chorus;
  }
  return sections;
}

/// The words that come back the most. Of two that come back together the last
/// one: the other leads to it.
Set<String>? _repeated(List<int> open, List<String> keys) {
  final counts = <String, int>{};
  for (final i in open) {
    if (keys[i].length >= 12) counts[keys[i]] = (counts[keys[i]] ?? 0) + 1;
  }
  String? best;
  for (final MapEntry(:key, :value) in counts.entries) {
    if (value > 1 && (best == null || value >= counts[best]!)) best = key;
  }
  return best == null ? null : {best};
}

/// Written in capitals among others that are not.
Set<String>? _capitals(
  List<int> open,
  List<Stanza> stanzas,
  List<String> keys,
) {
  bool capital(int i) {
    final text = stanzas[i].text.join();
    return _letter.allMatches(text).length >= 8 && text == text.toUpperCase();
  }

  final found = {
    for (final i in open)
      if (capital(i)) i,
  };
  final others = [
    for (final (i, key) in keys.indexed)
      if (key.isNotEmpty && !found.contains(i)) i,
  ];
  return found.isEmpty || others.isEmpty || found.length > others.length
      ? null
      : {for (final i in found) keys[i]};
}

/// The only stanza without a number, at the start or after the first verse.
Set<String>? _amongNumbered(
  List<int> open,
  List<SongSection?> sections,
  List<String> keys,
) {
  final verses = sections.where((s) => s == SongSection.verse).length;
  if (verses < 2 || open.length != 1) return null;
  final before = keys.take(open.single).where((k) => k.isNotEmpty).length;
  return before > 1 ? null : {keys[open.single]};
}
