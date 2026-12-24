/// Finds sheet music on a page by its staves: five long lines, all at the same
/// distance. It looks at the page as it is seen, so notes drawn, written with a
/// font, scanned or photographed are found alike. Pure Dart.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// Where a staff is, from its first to its fifth line: parts of the height of
/// the page, 0 at the top.
typedef Staff = ({double top, double bottom});

/// A page as it is seen: its staves, and where something is written on it.
class PageLook {
  const new({
    this.staves = const [],
    this.left = 0,
    this.right = 1,
    this.ink = const [],
    this.ratio = 1,
  });

  /// Looks at the light of the pixels of a page.
  factory of(
    Uint8List pixels, {
    required int width,
    required int height,
    required int stride,
    int step = 1,
  }) {
    final staves = findStaves(
      pixels,
      width: width,
      height: height,
      stride: stride,
      step: step,
    );
    final ratio = width / height;
    // Nobody asks where the ink is on a page without music.
    if (staves.isEmpty) return PageLook(ratio: ratio);
    final columns = Uint32List(width);
    final ink = <Staff>[];
    int? start;
    var last = 0;
    for (var y = 0; y < height; y++) {
      var dark = 0;
      var at = y * stride;
      for (var x = 0; x < width; x++, at += step) {
        if (pixels[at] < 128) {
          dark++;
          columns[x]++;
        }
      }
      if (dark < 3) continue;
      if (start != null && y - last > 4) {
        ink.add((top: start / height, bottom: (last + 1) / height));
        start = null;
      }
      start ??= y;
      last = y;
    }
    if (start != null) {
      ink.add((top: start / height, bottom: (last + 1) / height));
    }
    // A speck of dust does not make the page wider.
    final least = height * 0.003;
    final left = columns.indexWhere((n) => n > least);
    final right = columns.lastIndexWhere((n) => n > least);
    return PageLook(
      staves: staves,
      left: left < 0 ? 0 : left / width,
      right: right < 0 ? 1 : (right + 1) / width,
      ink: ink,
      ratio: ratio,
    );
  }

  final List<Staff> staves;

  /// Where the ink starts and ends across the page, from 0 to 1.
  final double left;
  final double right;

  /// The bands with something in them, from top to bottom.
  final List<Staff> ink;

  /// Width of the page over its height.
  final double ratio;

  /// Whether what is at [y] belongs to the music: on a staff, or in the room
  /// below it that has words and chords. Above the first one there may be a
  /// title.
  bool isMusic(double y) {
    for (final (i, staff) in staves.indexed) {
      final size = staff.bottom - staff.top;
      final next = staves.elementAtOrNull(i + 1);
      final end = next != null && next.top - staff.bottom < size * 5
          ? next.top
          : staff.bottom + size * 1.8;
      if (y > staff.top && y < end) return true;
    }
    return false;
  }

  /// Whether what is at [y] is written on the lines: notes, not words.
  bool isOnStaff(double y) => staves.any((staff) {
    final edge = (staff.bottom - staff.top) * 0.12;
    return y > staff.top - edge && y < staff.bottom + edge;
  });
}

/// How wide a page is drawn to look for staves.
const staffImageWidth = 1000;

/// A page is looked at in strips: a line that leans a little is still level in
/// each of them.
const _strips = 24;

/// Strips that must see a staff.
const _leastStrips = 5;

/// The staves of a page from the light of its pixels, from top to bottom.
/// [stride] is the bytes from a row to the next, [step] from a pixel to the
/// next.
List<Staff> findStaves(
  Uint8List pixels, {
  required int width,
  required int height,
  required int stride,
  int step = 1,
}) {
  // Print is black, a pale scan is grey: no one measure of dark is good for
  // both.
  var best = const <Staff>[];
  for (final dark in _darks) {
    final staves = _staves(
      pixels,
      width: width,
      height: height,
      stride: stride,
      step: step,
      dark: dark,
    );
    if (staves.length > best.length) best = staves;
  }
  return best;
}

const _darks = [170, 205, 130, 228];

List<Staff> _staves(
  Uint8List pixels, {
  required int width,
  required int height,
  required int stride,
  required int step,
  required int dark,
}) {
  final stripWidth = width ~/ _strips;
  if (stripWidth < 8) return const [];
  final found = <_Track>[];
  for (var strip = 0; strip < _strips; strip++) {
    final lines = _linesIn(
      pixels,
      left: strip * stripWidth,
      width: stripWidth,
      height: height,
      stride: stride,
      step: step,
      dark: dark,
    );
    for (final (:top, :gap) in _fives(lines, width)) {
      final same = found.where((t) => t.goesOn(top, gap, strip)).firstOrNull;
      if (same == null) {
        found.add(_Track(top, gap, strip));
      } else {
        same.add(top, gap, strip);
      }
    }
  }
  final staves = [
    for (final t in found)
      if (t.count >= _leastStrips)
        (top: t.top / height, bottom: (t.bottom + 1) / height),
  ]..sort((a, b) => a.top.compareTo(b.top));
  // Six lines, as in a tablature, are found twice.
  final result = <Staff>[];
  for (final s in staves) {
    if (result.isNotEmpty && s.top < result.last.bottom) {
      final last = result.removeLast();
      result.add((top: last.top, bottom: math.max(last.bottom, s.bottom)));
    } else {
      result.add(s);
    }
  }
  return result;
}

/// The middle of every thin line that crosses a strip from side to side.
List<double> _linesIn(
  Uint8List pixels, {
  required int left,
  required int width,
  required int height,
  required int stride,
  required int step,
  required int dark,
}) {
  final least = (width * 0.8).ceil();
  final lines = <double>[];
  int? start;
  for (var y = 0; y <= height; y++) {
    var count = 0;
    if (y < height) {
      var at = y * stride + left * step;
      for (var x = 0; x < width; x++, at += step) {
        if (pixels[at] < dark) {
          count++;
        } else if (x - count >= width - least) {
          break;
        }
      }
    }
    if (count >= least) {
      start ??= y;
    } else if (start != null) {
      if (y - start <= _thickest) lines.add((start + y - 1) / 2);
      start = null;
    }
  }
  return lines;
}

const _thickest = 5;

/// Five lines at the same distance, with no others going on above and below:
/// those would be a table or ruled paper.
Iterable<({double top, double gap})> _fives(
  List<double> lines,
  int width,
) sync* {
  final widest = width * 0.024;
  bool has(double y, double slack) =>
      lines.any((line) => (line - y).abs() <= slack);
  for (var i = 0; i < lines.length; i++) {
    for (var j = i + 1; j < lines.length; j++) {
      final gap = lines[j] - lines[i];
      if (gap < 4) continue;
      if (gap > widest) break;
      final slack = math.max(1.1, gap * 0.14);
      final top = lines[i];
      final last = lines
          .where((line) => (line - top - gap * 4).abs() <= slack * 1.6)
          .firstOrNull;
      if (last == null) continue;
      final exact = (last - top) / 4;
      if (![1, 2, 3].every((n) => has(top + exact * n, slack))) continue;
      if (has(top - exact, slack) && has(top - exact * 2, slack)) continue;
      if (has(last + exact, slack) && has(last + exact * 2, slack)) continue;
      yield (top: top, gap: exact);
      break;
    }
  }
}

/// A staff followed from strip to strip.
class _Track {
  new(this._top, this._gap, this._strip) : _sum = _top, _gaps = _gap;

  double _top;
  double _gap;
  int _strip;
  double _sum;
  double _gaps;
  int count = 1;

  double get top => _sum / count;
  double get bottom => top + _gaps / count * 4;

  bool goesOn(double top, double gap, int strip) =>
      strip > _strip &&
      (top - _top).abs() <= _gap * 0.6 * math.min(strip - _strip, 3) &&
      (gap - _gap).abs() <= _gap * 0.15 + 0.5;

  void add(double top, double gap, int strip) {
    _top = top;
    _gap = gap;
    _strip = strip;
    _sum += top;
    _gaps += gap;
    count++;
  }
}
