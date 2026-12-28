/// Finds the columns of a page. Songbooks print two songs side by side, or the
/// last verses in small next to the first ones; read straight across, the
/// lines of two verses would become one.
library;

import 'dart:math' as math;

import 'package:song_format/song_format.dart' show isChordLine;

import 'package:songbook_reader/src/text_layout.dart';

/// Words close enough to be read together.
class _Run {
  new(this.words)
    : left = words.first.left,
      right = words.last.right,
      top = median([for (final w in words) w.top]),
      bottom = median([for (final w in words) w.bottom]),
      text = words.map((w) => w.text).join(' ');

  final List<PositionedWord> words;
  final double left;
  final double right;
  final double top;
  final double bottom;
  final String text;
  double get height => bottom - top;
  bool get bold => words.every((w) => w.bold);

  /// Whether a new column could start at [x], inside the run: the words on the
  /// left came close to it.
  int? opensAt(double x) {
    for (var i = 1; i < words.length; i++) {
      final gap = words[i].left - words[i - 1].right;
      final off = (words[i].left - x).abs();
      if (off < height * 0.3 && gap > height * 0.55 ||
          off < height * 0.12 && gap > height * 0.25) {
        return i;
      }
    }
    return null;
  }

  late final bool isLyrics = words.length >= 2 && !isChordLine(text);
}

/// Where two facing pages meet, on a sheet [width] wide: the widest strip near
/// the middle that no word crosses.
double? spineOf(List<PositionedWord> words, double width) {
  final sorted = [...words]..sort((a, b) => a.left.compareTo(b.left));
  double? spine;
  var widest = width * 0.03;
  var reached = sorted.first.right;
  for (final (i, w) in sorted.indexed) {
    final gap = w.left - reached;
    final middle = reached + gap / 2;
    if (gap > widest &&
        (middle / width - 0.5).abs() < 0.1 &&
        math.min(i, sorted.length - i) >= 8) {
      widest = gap;
      spine = middle;
    }
    reached = math.max(reached, w.right);
  }
  return spine;
}

/// The groups of words of a page in the order they are read.
List<List<PositionedWord>> readingOrder(List<PositionedWord> words) {
  final runs = <_Run>[];
  for (final row in rowsOf(words)) {
    var run = <PositionedWord>[];
    for (final w in row) {
      // The number after a title belongs to it, however far.
      final number =
          w.bold &&
          RegExp(r'^\d{1,4}$').hasMatch(w.text) &&
          identical(w, row.last);
      if (run.isNotEmpty &&
          w.left - run.last.right > w.height * 1.7 &&
          !(number && run.last.bold)) {
        runs.add(_Run(run));
        run = [];
      }
      run.add(w);
    }
    runs.add(_Run(run));
  }
  return [
    for (final part in _split(runs, 0))
      if (part.isNotEmpty) [for (final run in part) ...run.words],
  ];
}

typedef _Gutter = ({double x, double top, double bottom, int score});

List<List<_Run>> _split(List<_Run> runs, int depth) {
  final gutter = depth > 6 ? null : _findGutter(runs);
  if (gutter == null) return [runs];
  // What is above and the start of the left column are read in one go.
  final left = <_Run>[];
  final right = <_Run>[];
  final below = <_Run>[];
  for (final r in runs) {
    final middle = (r.top + r.bottom) / 2;
    if (middle < gutter.top) {
      left.add(r);
    } else if (middle > gutter.bottom) {
      below.add(r);
    } else if (r.left >= gutter.x) {
      right.add(r);
    } else if (r.opensAt(gutter.x + r.height * 0.14) case final at?) {
      left.add(_Run(r.words.sublist(0, at)));
      right.add(_Run(r.words.sublist(at)));
    } else {
      left.add(r);
    }
  }
  final parts = <List<_Run>>[];
  for (final (l, r) in _bySong(left, right)) {
    parts
      ..addAll(_split(l, depth + 1))
      ..addAll(_split(r, depth + 1));
  }
  if (below.isNotEmpty) parts.addAll(_split(below, depth + 1));
  return parts;
}

/// A vertical strip with nothing on it and lines of words on both sides.
_Gutter? _findGutter(List<_Run> runs) {
  final lyrics = runs.where((r) => r.isLyrics).toList();
  if (lyrics.length < 8) return null;
  final em = median([for (final r in lyrics) r.height]) / 0.7;
  final ys = [...runs]..sort((a, b) => a.top.compareTo(b.top));
  _Gutter? best;
  final tried = <int>{};
  for (final candidate in lyrics) {
    final x = candidate.left - em * 0.1;
    if (!tried.add((x / (em * 0.5)).round())) continue;
    var from = double.negativeInfinity;
    final crossing = [
      for (final r in ys)
        if (r.left < x &&
            r.right > x - em * 0.2 &&
            r.opensAt(candidate.left) == null)
          r,
    ];
    for (final edge in [...crossing, null]) {
      final to = edge?.top ?? double.infinity;
      final found = _between(runs, lyrics, x, from, to, em);
      if (found != null && found.score > (best?.score ?? 0)) best = found;
      if (edge != null) from = edge.bottom;
    }
  }
  return best;
}

/// The column on the right of [x] between two heights, as tall as its lines.
_Gutter? _between(
  List<_Run> runs,
  List<_Run> lyrics,
  double x,
  double from,
  double to,
  double em,
) {
  final left = <_Run>[];
  final right = <_Run>[];
  for (final r in lyrics) {
    if (r.top < from || r.bottom > to) continue;
    (r.left >= x || r.opensAt(x + em * 0.1) != null ? right : left).add(r);
  }
  if (left.length < 3 || right.length < 4) return null;
  // Words spread over a line also leave holes; a column has an edge.
  bool aligned(double Function(_Run) edge) {
    final at = median([for (final r in right) edge(r)]);
    final near = right.where((r) => (edge(r) - at).abs() < em * 0.4).length;
    return near >= right.length * 0.6;
  }

  if (!aligned((r) => r.left < x ? x + em * 0.1 : r.left) &&
      !aligned((r) => r.right)) {
    return null;
  }
  // A line and its echo, "(e tu lo sai)", go together.
  final echoes = right.where((r) => r.text.startsWith('(')).length;
  if (echoes * 2 > right.length) return null;

  // Its first and last line, with the chords and the short lines around.
  var top = right.map((r) => r.top).reduce((a, b) => a < b ? a : b);
  var bottom = right.map((r) => r.bottom).reduce((a, b) => a > b ? a : b);
  final edge = median([for (final r in right) math.max(x, r.left)]);
  for (final r in runs) {
    if (r.left < x || r.top < from || r.bottom > to) continue;
    if (r.top >= bottom && r.top < bottom + em * 1.5) bottom = r.bottom;
  }
  for (final r in runs.reversed) {
    if (r.left < x || r.top < from || r.bottom > to) continue;
    if (r.bottom <= top &&
        r.bottom > top - em * 1.2 &&
        (r.left - edge).abs() < em * 0.4) {
      top = r.top;
    }
  }
  return (
    x: x,
    top: top,
    bottom: bottom,
    score: left.length < right.length ? left.length : right.length,
  );
}

/// Verses printed next to a song belong to it, not to the song below: where
/// the left column starts with a title, it is cut at the next ones, if there
/// the right column has a space too.
List<(List<_Run>, List<_Run>)> _bySong(List<_Run> left, List<_Run> right) {
  left.sort((a, b) => a.top.compareTo(b.top));
  right.sort((a, b) => a.top.compareTo(b.top));
  final body = median([
    for (final r in left)
      if (r.isLyrics) r.height,
  ]);
  final heavy = left.where((r) => r.isLyrics && r.bold).length;
  final light = left.where((r) => r.isLyrics && !r.bold).length;
  bool title(_Run r) =>
      !isChordLine(r.text) &&
      (r.height > body * 1.15 || (r.bold && heavy * 3 < light));
  final top = left.where((r) => !isChordLine(r.text)).firstOrNull;
  if (top == null || !title(top)) return [(left, right)];

  final parts = <(List<_Run>, List<_Run>)>[];
  var l = <_Run>[];
  var r = <_Run>[];
  var next = 0;
  for (final run in left) {
    if (title(run) && l.length > 3) {
      final before = right.where((s) => s.top < run.top).lastOrNull;
      final after = right.where((s) => s.top >= run.top).firstOrNull;
      final space = before == null || after == null
          ? double.infinity
          : after.top - before.bottom;
      if (space > body * 3) {
        while (next < right.length && right[next].top < run.top) {
          r.add(right[next++]);
        }
        parts.add((l, r));
        l = [];
        r = [];
      }
    }
    l.add(run);
  }
  r.addAll(right.skip(next));
  parts.add((l, r));
  return parts;
}
