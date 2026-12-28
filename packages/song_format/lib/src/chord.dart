/// Chord symbols: parsing (English and Italian notation), transposition and
/// rendering. Pure Dart, no Flutter dependency, safe to use inside isolates.
library;

import 'package:equatable/equatable.dart';

enum Notation {
  /// C D E F G A B
  english,

  /// Do Re Mi Fa Sol La Si
  italian,
}

const _englishSharp = [
  'C',
  'C#',
  'D',
  'D#',
  'E',
  'F',
  'F#',
  'G',
  'G#',
  'A',
  'A#',
  'B',
];
const _englishFlat = [
  'C',
  'Db',
  'D',
  'Eb',
  'E',
  'F',
  'Gb',
  'G',
  'Ab',
  'A',
  'Bb',
  'B',
];
const _italianSharp = [
  'Do',
  'Do#',
  'Re',
  'Re#',
  'Mi',
  'Fa',
  'Fa#',
  'Sol',
  'Sol#',
  'La',
  'La#',
  'Si',
];
const _italianFlat = [
  'Do',
  'Reb',
  'Re',
  'Mib',
  'Mi',
  'Fa',
  'Solb',
  'Sol',
  'Lab',
  'La',
  'Sib',
  'Si',
];

/// Keys conventionally written with flats.
const _flatKeys = {5, 10, 3, 8, 1}; // F, Bb, Eb, Ab, Db

const _naturals = <String, int>{
  'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11, 'H': 11,
  // Italian names; longest first in the regex so "Sol" wins over "So".
  'DO': 0, 'RE': 2, 'MI': 4, 'FA': 5, 'SOL': 7, 'LA': 9, 'SI': 11,
};

// Root: Italian or English note name, optional accidental.
// Suffix: a restricted grammar of chord qualities, so that ordinary words
// ("Cosa", "Dove") are not mistaken for chords.
final _chordRegex = RegExp(
  '^($_italianName|[A-H])'
  '([#♯b♭]?)'
  r'((?:maj|Maj|MAJ|min|m|M|-|dim|°|o|ø|aug|\+|sus|add|Δ|/?\d{1,2}(?:[#♯b♭](?!\d))?|[#♯b♭](?=\d)|\((?:maj|[#♯b♭])?(?:\d{1,2}[,/]?[#♯b♭]?)+\))*)'
  '(?:/($_italianName|[A-H])([#♯b♭]?))?\$',
);

// Some books write minor chords and basses in small letters.
const _italianName =
    'Do|Re|Mi|Fa|Sol|La|Si|DO|RE|MI|FA|SOL|LA|SI|do|re|mi|fa|sol|la|si';

int _accidentalOffset(String a) => switch (a) {
  '#' || '♯' => 1,
  'b' || '♭' => -1,
  _ => 0,
};

/// A parsed chord symbol such as `C#m7/G#` or `Sol7`.
class Chord extends Equatable {
  const new({
    required this.root,
    required this.suffix,
    this.bass,
    this.flat = false,
  });

  /// Pitch class of the root, 0 = C.
  final int root;

  /// Quality as written, e.g. `m7`, `sus4`, `` for a major triad.
  /// Italian minor written as `-` is normalized to `m`.
  final String suffix;

  /// Pitch class of the bass note for slash chords.
  final int? bass;

  /// Whether the original spelling used flats.
  final bool flat;

  bool get isMinor => suffix.startsWith('m') && !suffix.startsWith('maj');

  static Chord? tryParse(String input) {
    final token = input.trim();
    // "Solo" is who plays, not a diminished chord.
    if (token.isEmpty || token.length > 14 || token.toLowerCase() == 'solo') {
      return null;
    }
    final m = _chordRegex.firstMatch(token);
    if (m == null) return null;
    final rootName = m.group(1)!;
    final root = _pitch(rootName, m.group(2)!);
    if (root == null) return null;
    var suffix = m.group(3)!;
    if (suffix.startsWith('-')) suffix = 'm${suffix.substring(1)}';
    int? bass;
    if (m.group(4) != null) {
      bass = _pitch(m.group(4)!, m.group(5) ?? '');
      if (bass == null) return null;
    }
    final flat = m.group(2) == 'b' || m.group(2) == '♭';
    return Chord(root: root, suffix: suffix, bass: bass, flat: flat);
  }

  static int? _pitch(String name, String accidental) {
    final natural = _naturals[name.length == 1 ? name : name.toUpperCase()];
    if (natural == null) return null;
    return (natural + _accidentalOffset(accidental)) % 12;
  }

  Chord transpose(int semitones) => semitones == 0
      ? this
      : Chord(
          root: (root + semitones) % 12,
          suffix: suffix,
          bass: bass == null ? null : (bass! + semitones) % 12,
          flat: flat,
        );

  /// Renders the chord. [preferFlats] decides enharmonic spelling; pass the
  /// result of [preferFlatsFor] for the song key.
  String format(Notation notation, {required bool preferFlats}) {
    final names = switch ((notation, preferFlats)) {
      (Notation.english, false) => _englishSharp,
      (Notation.english, true) => _englishFlat,
      (Notation.italian, false) => _italianSharp,
      (Notation.italian, true) => _italianFlat,
    };
    final b = bass == null ? '' : '/${names[bass!]}';
    // Italian songbooks write minor as "Mi-", not "Mim".
    final quality = notation == Notation.italian && isMinor
        ? suffix.replaceFirst(RegExp('^m(in)?'), '-')
        : suffix;
    return '${names[root]}$quality$b';
  }

  /// Name of a pitch class in the given notation.
  static String noteName(
    int pitch,
    Notation notation, {
    bool preferFlats = false,
  }) => Chord(
    root: pitch % 12,
    suffix: '',
  ).format(notation, preferFlats: preferFlats);

  /// Spelling convention for a key whose tonic is [keyRoot].
  static bool preferFlatsFor(int keyRoot, {bool minor = false}) =>
      _flatKeys.contains(minor ? (keyRoot + 3) % 12 : keyRoot);

  @override
  List<Object?> get props => [root, suffix, bass];

  @override
  String toString() => format(Notation.english, preferFlats: flat);
}

/// Estimated key of a song from its chords: the major or minor key whose
/// diatonic chords explain most of them, ties broken by the first chord.
({int root, bool minor})? estimateKey(List<Chord> chords) {
  if (chords.isEmpty) return null;
  const majorDegrees = [0, 2, 4, 5, 7, 9, 11];
  const majorMinorDegrees = {2, 4, 9}; // ii, iii, vi are minor
  var best = (score: -1.0, root: 0, minor: false);
  for (var tonic = 0; tonic < 12; tonic++) {
    var score = 0.0;
    for (final c in chords) {
      final degree = (c.root - tonic) % 12;
      if (!majorDegrees.contains(degree)) continue;
      final expectsMinor = majorMinorDegrees.contains(degree);
      score += expectsMinor == c.isMinor ? 1 : 0.4;
    }
    final first = chords.first;
    if ((first.root - tonic) % 12 == 0 && !first.isMinor) score += 0.5;
    if ((first.root - tonic) % 12 == 9 && first.isMinor) score += 0.5;
    if (score > best.score) best = (score: score, root: tonic, minor: false);
  }
  // Prefer the relative minor when the song starts and ends on it.
  final relativeMinor = (best.root + 9) % 12;
  if (chords.first.root == relativeMinor &&
      chords.first.isMinor &&
      chords.last.root == relativeMinor) {
    return (root: relativeMinor, minor: true);
  }
  return (root: best.root, minor: best.minor);
}

/// Normalizes a transposition into -5..+6 so the shortest way round is used.
int normalizeTranspose(int semitones) {
  final s = semitones % 12;
  return s > 6 ? s - 12 : s;
}
