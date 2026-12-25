/// Fills in the chords a songbook leaves out. Songbooks often print them on
/// the first verse only: the others are played alike.
library;

import 'package:song_format/src/chord.dart';
import 'package:song_format/src/song_sections.dart';
import 'package:song_format/src/syllables.dart';

/// A text with chords proposed, and where each of them starts in it.
typedef CompletedChords = ({String body, Set<int> proposed});

final _chord = RegExp(r'\[([^\]\n]{1,16})\]');
final _word = RegExp(r"[\p{L}'’]+", unicode: true);

/// "(Interlude)", "RE- SOL DO (last time)": said to who plays, not sung.
final _note = RegExp(r'^\s*\(.*\)\s*$');
bool _isSung(String line) =>
    !_note.hasMatch(line) &&
    line
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .take(2)
            .where((w) => Chord.tryParse(w) != null)
            .length <
        2;

final _directive = RegExp(r'^\s*\{\s*([a-zA-Z_]+)');

/// Proposes chords for the lines of [body] that have none. Those already there
/// are never touched. For every line, in order:
///
/// - the same words elsewhere in the song;
/// - the same line of another stanza of the same kind: verses are played like
///   verses, a chorus like a chorus;
/// - the lines before it in its own stanza, when the first half of it has
///   chords and the second none.
CompletedChords completeChords(String body) {
  final stanzas = _stanzas(body);
  final byWords = <String, _Line>{};
  for (final s in stanzas) {
    for (final line in s.lines) {
      if (line.chords.isNotEmpty) byWords.putIfAbsent(line.key, () => line);
    }
  }

  final models = <_Line, _Line>{};
  for (final (i, stanza) in stanzas.indexed) {
    final alike = _alike(stanzas, i);
    for (final (n, line) in stanza.lines.indexed) {
      if (line.chords.isNotEmpty || !_isSung(line.text)) continue;
      final model =
          byWords[line.key] ?? _sameLine(alike, n) ?? _before(stanza, n);
      if (model != null) models[line] = model;
    }
  }

  final result = StringBuffer();
  final proposed = <int>{};
  var end = 0;
  for (final MapEntry(key: line, value: model) in models.entries) {
    for (final (:at, :name) in _moved(model, line)) {
      result.write(body.substring(end, line.start + at));
      end = line.start + at;
      // Played after the last word.
      if (at == line.text.length) result.write(' ');
      proposed.add(result.length);
      result.write('[$name]');
    }
  }
  result.write(body.substring(end));
  return (body: result.toString(), proposed: proposed);
}

class _Line {
  factory of(String source, int start) {
    final chords = <_Placed>[];
    final text = StringBuffer();
    var end = 0;
    for (final m in _chord.allMatches(source)) {
      text.write(source.substring(end, m.start));
      chords.add((at: text.length, name: m.group(1)!));
      end = m.end;
    }
    text.write(source.substring(end));
    return _Line._(text.toString(), start, chords);
  }

  new _(this.text, this.start, this.chords);

  /// The words, without chords.
  final String text;

  /// Where it starts in the song.
  final int start;
  final List<_Placed> chords;

  /// What is sung, to tell whether two lines are the same.
  late final String key = [
    for (final m in _word.allMatches(text.substring(_label)))
      m.group(0)!.toLowerCase(),
  ].join(' ');

  int get _label => inlineSectionLabel(text)?.end ?? 0;

  /// Where every syllable starts, and whether a word starts with it.
  late final List<({int at, bool opens})> syllables = [
    for (final m in _word.allMatches(text))
      if (m.start >= _label)
        for (final s in syllableStarts(m.group(0)!))
          (at: m.start + s, opens: s == 0),
  ];
}

typedef _Placed = ({int at, String name});
typedef _Stanza = ({List<_Line> lines, SongSection? section});

/// The groups of lines of words, with the part of the song each is.
List<_Stanza> _stanzas(String body) {
  final blocks = <({List<_Line> lines, SongSection? section})>[];
  var lines = <_Line>[];
  SongSection? marked;
  SongSection? named;
  void close() {
    if (lines.isEmpty) return;
    blocks.add((lines: lines, section: marked ?? named));
    lines = [];
    named = null;
  }

  var start = 0;
  for (final source in body.split('\n')) {
    final directive = _directive.firstMatch(source)?.group(1)?.toLowerCase();
    if (directive != null) {
      switch (directive) {
        case 'soc' || 'start_of_chorus':
          close();
          marked = SongSection.chorus;
        case 'sov' || 'start_of_verse':
          close();
          marked = SongSection.verse;
        case 'sob' || 'start_of_bridge':
          close();
          marked = SongSection.bridge;
        case 'eoc' ||
            'eov' ||
            'eob' ||
            'end_of_chorus' ||
            'end_of_verse' ||
            'end_of_bridge':
          close();
          marked = null;
      }
    } else if (source.trim().isEmpty) {
      close();
    } else if (sectionLabel.hasMatch(source)) {
      close();
      named = sectionOf(source);
    } else {
      final line = _Line.of(source, start);
      final label = inlineSectionLabel(line.text)?.label;
      if (label != null) {
        close();
        named = sectionOf(label);
      }
      // An intro has chords and no words.
      if (line.syllables.isNotEmpty) lines.add(line);
    }
    start += source.length + 1;
  }
  close();
  final sections = recognizeSections([
    for (final b in blocks)
      (text: [for (final l in b.lines) l.text], section: b.section),
  ]);
  return [
    for (final (i, b) in blocks.indexed) (lines: b.lines, section: sections[i]),
  ];
}

/// The stanzas with chords of the same kind as the one at [index]: first those
/// as long as it, with the most chords, near it.
List<_Stanza> _alike(List<_Stanza> stanzas, int index) {
  final stanza = stanzas[index];
  // A stanza without a name is a verse, as far as anyone knows.
  SongSection kind(_Stanza s) => s.section ?? SongSection.verse;
  int chorded(_Stanza s) => s.lines.where((l) => l.chords.isNotEmpty).length;
  final found = [
    for (final (i, s) in stanzas.indexed)
      if (i != index &&
          kind(s) == kind(stanza) &&
          kind(s) != SongSection.other &&
          chorded(s) > 0)
        (
          stanza: s,
          score:
              (s.lines.length == stanza.lines.length ? 2.0 : 0.0) +
              chorded(s) / s.lines.length -
              (i - index).abs() * 0.05,
        ),
  ]..sort((a, b) => b.score.compareTo(a.score));
  return [for (final f in found) f.stanza];
}

/// Line [n] in the first of [alike] that has chords there; a stanza that goes
/// on longer starts its tune again.
_Line? _sameLine(List<_Stanza> alike, int n) {
  for (final s in alike) {
    final line = s.lines[n % s.lines.length];
    if (line.chords.isNotEmpty) return line;
    // It has chords nearly everywhere: here there are none to play.
    if (s.lines.where((l) => l.chords.isNotEmpty).length >
        s.lines.length * 0.7) {
      return null;
    }
  }
  return null;
}

/// The tune of a stanza often comes twice: "A B A B" with chords on "A B".
_Line? _before(_Stanza stanza, int n) {
  final lines = stanza.lines;
  final first = lines.indexWhere((l) => l.chords.isEmpty);
  if (first < 2 ||
      lines.length % first != 0 ||
      lines.skip(first).any((l) => l.chords.isNotEmpty)) {
    return null;
  }
  return lines[n % first];
}

/// The chords of [model] on the syllables of [line] where they fall when it is
/// sung to the same tune.
List<_Placed> _moved(_Line model, _Line line) {
  final from = model.syllables;
  final to = line.syllables;
  final result = <_Placed>[];
  var least = 0;
  for (final (:at, :name) in model.chords) {
    final after = model.text.substring(at).trim().isEmpty;
    if (after) {
      result.add((at: line.text.length, name: name));
      continue;
    }
    var n = from.lastIndexWhere((s) => s.at <= at);
    if (n < 0) n = 0;
    // Lines start and end alike; what they have more or less is in between.
    final wanted = n < from.length / 2 ? n : to.length - (from.length - n);
    var target = wanted.clamp(least, to.length - 1);
    if (from[n].opens && from.length != to.length && !to[target].opens) {
      for (final near in [target + 1, target - 1]) {
        if (near >= least && near < to.length && to[near].opens) {
          target = near;
          break;
        }
      }
    }
    least = target;
    result.add((at: to[target].at, name: name));
  }
  return result;
}
