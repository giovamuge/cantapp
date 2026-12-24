/// Guitar fingerings: common open shapes, otherwise a movable barre shape
/// (E-shape rooted on the 6th string or A-shape on the 5th, whichever is
/// lower).
library;

import 'package:song_format/src/chord.dart';

/// Frets from low E to high E; -1 = muted, 0 = open.
class GuitarShape {
  const new(this.frets, {this.simplified = false});
  final List<int> frets;

  /// The chord's quality was reduced to a basic one (e.g. `9` shown as `7`).
  final bool simplified;

  int get minFret {
    final fretted = frets.where((f) => f > 0);
    return fretted.isEmpty ? 0 : fretted.reduce((a, b) => a < b ? a : b);
  }

  int get maxFret => frets.reduce((a, b) => a > b ? a : b);
}

enum _Quality {
  major,
  minor,
  seventh,
  minor7,
  major7,
  sus4,
  sus2,
  dim,
  aug,
  sixth,
}

(_Quality, bool) _quality(String suffix) {
  final s = suffix.replaceAll('Δ', 'maj7');
  return switch (s) {
    '' => (_Quality.major, false),
    'm' || 'min' => (_Quality.minor, false),
    '7' => (_Quality.seventh, false),
    'm7' || 'min7' => (_Quality.minor7, false),
    'maj7' || 'M7' || 'Maj7' => (_Quality.major7, false),
    'sus4' || 'sus' => (_Quality.sus4, false),
    'sus2' => (_Quality.sus2, false),
    'dim' || '°' || 'o' || 'dim7' || '°7' => (_Quality.dim, false),
    'aug' || '+' => (_Quality.aug, false),
    '6' => (_Quality.sixth, false),
    _ when s.startsWith('maj') || s.startsWith('M') => (_Quality.major7, true),
    _ when s.startsWith('m') && s.contains('7') => (_Quality.minor7, true),
    _ when s.startsWith('m') => (_Quality.minor, true),
    _ when s.contains('sus') => (_Quality.sus4, true),
    _ when s.contains('7') || s.contains('9') || s.contains('13') => (
      _Quality.seventh,
      true,
    ),
    _ => (_Quality.major, true),
  };
}

// Open shapes keyed by "root:quality".
const _open = <String, List<int>>{
  '0:major': [-1, 3, 2, 0, 1, 0], // C
  '0:seventh': [-1, 3, 2, 3, 1, 0],
  '0:major7': [-1, 3, 2, 0, 0, 0],
  '2:major': [-1, -1, 0, 2, 3, 2], // D
  '2:minor': [-1, -1, 0, 2, 3, 1],
  '2:seventh': [-1, -1, 0, 2, 1, 2],
  '2:minor7': [-1, -1, 0, 2, 1, 1],
  '2:major7': [-1, -1, 0, 2, 2, 2],
  '2:sus4': [-1, -1, 0, 2, 3, 3],
  '2:sus2': [-1, -1, 0, 2, 3, 0],
  '4:major': [0, 2, 2, 1, 0, 0], // E
  '4:minor': [0, 2, 2, 0, 0, 0],
  '4:seventh': [0, 2, 0, 1, 0, 0],
  '4:minor7': [0, 2, 0, 0, 0, 0],
  '4:sus4': [0, 2, 2, 2, 0, 0],
  '5:major7': [-1, -1, 3, 2, 1, 0], // F
  '7:major': [3, 2, 0, 0, 0, 3], // G
  '7:seventh': [3, 2, 0, 0, 0, 1],
  '9:major': [-1, 0, 2, 2, 2, 0], // A
  '9:minor': [-1, 0, 2, 2, 1, 0],
  '9:seventh': [-1, 0, 2, 0, 2, 0],
  '9:minor7': [-1, 0, 2, 0, 1, 0],
  '9:major7': [-1, 0, 2, 1, 2, 0],
  '9:sus4': [-1, 0, 2, 2, 3, 0],
  '9:sus2': [-1, 0, 2, 2, 0, 0],
  '11:seventh': [-1, 2, 1, 2, 0, 2], // B7
};

// Movable shapes relative to the barre fret (root on string 6 or 5).
const _eShape = <_Quality, List<int>>{
  _Quality.major: [0, 2, 2, 1, 0, 0],
  _Quality.minor: [0, 2, 2, 0, 0, 0],
  _Quality.seventh: [0, 2, 0, 1, 0, 0],
  _Quality.minor7: [0, 2, 0, 0, 0, 0],
  _Quality.major7: [0, -1, 1, 1, 0, -1],
  _Quality.sus4: [0, 2, 2, 2, 0, 0],
  _Quality.aug: [0, 3, 2, 1, 1, 0],
  _Quality.sixth: [0, -1, -1, 1, 2, 0],
};
const _aShape = <_Quality, List<int>>{
  _Quality.major: [-1, 0, 2, 2, 2, 0],
  _Quality.minor: [-1, 0, 2, 2, 1, 0],
  _Quality.seventh: [-1, 0, 2, 0, 2, 0],
  _Quality.minor7: [-1, 0, 2, 0, 1, 0],
  _Quality.major7: [-1, 0, 2, 1, 2, 0],
  _Quality.sus4: [-1, 0, 2, 2, 3, 0],
  _Quality.sus2: [-1, 0, 2, 2, 0, 0],
  _Quality.dim: [-1, 0, 1, 2, 1, -1],
  _Quality.aug: [-1, 0, 3, 2, 2, 1],
  _Quality.sixth: [-1, 0, 2, 2, 2, 2],
};

GuitarShape guitarShapeFor(Chord chord) {
  final (quality, simplified) = _quality(chord.suffix);
  final open = _open['${chord.root}:${quality.name}'];
  if (open != null) return GuitarShape(open, simplified: simplified);

  final eFret = (chord.root - 4) % 12; // low E string
  final aFret = (chord.root - 9) % 12; // A string
  final e = _eShape[quality];
  final a = _aShape[quality];
  // At fret 0 a movable shape is simply the open chord, which is valid.
  final useE = e != null && (a == null || eFret <= aFret);
  final (shape, fret) = useE ? (e, eFret) : (a!, aFret);
  return GuitarShape([
    for (final f in shape)
      if (f < 0) -1 else f + fret,
  ], simplified: simplified);
}
