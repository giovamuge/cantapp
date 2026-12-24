/// The songs written as sheet music: which they are, and where on the pages.
library;

import 'dart:math' as math;

import 'package:import_repository/src/song_titles.dart';
import 'package:song_format/song_format.dart';
import 'package:songbook_reader/songbook_reader.dart';

/// A place in the book: a page and how far down.
typedef BookPlace = ({int page, double y});

/// The pieces of pages with the song between [from] and [to], when it is to be
/// read from the notes. Empty when its words and chords are written out, even
/// if a few notes come with them.
List<ScorePart> scoreOf(
  List<ExtractedLine> content,
  Map<int, PageLook> scores, {
  required BookPlace from,
  required BookPlace? to,
}) {
  if (scores.isEmpty) return const [];
  final last = [
    from.page,
    ?to?.page,
    if (to == null) ...[...scores.keys, for (final l in content) l.page],
  ].reduce(math.max);

  final parts = <ScorePart>[];
  var staves = 0;
  for (var page = from.page; page <= last; page++) {
    final look = scores[page];
    // The words that go on after the notes, on a page of their own.
    final written = content.where((l) => l.page == page && !l.isBlank);
    if (look == null && written.isEmpty) continue;
    final top = page == from.page ? from.y : 0.0;
    final bottom = page == to?.page ? to!.y : 1.0;
    bool inside(Staff band) {
      final middle = (band.top + band.bottom) / 2;
      return middle > top && middle < bottom;
    }

    final here = look?.staves.where(inside).length ?? 0;
    if (here == 0 && written.isEmpty) continue;
    staves += here;
    final part = look == null
        ? _whole(page, top, bottom, scores.values.first)
        : _trimmed(page, look, look.ink.where(inside).toList());
    if (part != null) parts.add(part);
  }
  if (staves == 0) return const [];
  final readable = content.where(
    (l) => !l.isMusic && l.text.contains('[') && plainText(l.text).length > 8,
  );
  return readable.length >= staves * 2 ? const [] : parts;
}

ScorePart? _trimmed(int page, PageLook look, List<Staff> ink) {
  if (ink.isEmpty) return null;
  const air = 0.006;
  return _part(
    page,
    math.max(0, look.left - air),
    math.max(0, ink.first.top - air),
    math.min(1, look.right + air),
    math.min(1, ink.last.bottom + air),
    look.ratio,
  );
}

ScorePart? _whole(int page, double top, double bottom, PageLook like) =>
    bottom - top < 0.02 ? null : _part(page, 0, top, 1, bottom, like.ratio);

ScorePart _part(
  int page,
  double left,
  double top,
  double right,
  double bottom,
  double pageRatio,
) => ScorePart(
  page: page,
  left: left,
  top: top,
  right: right,
  bottom: bottom,
  ratio: pageRatio * (right - left) / (bottom - top),
);

final _words = RegExp(r"[\p{L}'’]+", unicode: true);

/// The words that can be read around the notes, to find the song by: what is
/// not a word is left to the picture.
String wordsOfScore(String body) {
  final lines = <String>[];
  for (final line in body.split('\n')) {
    final text = plainText(line)
        .replaceAll(RegExp(r'_+|\s[-–—]+(?=\s|$)'), ' ')
        .trim();
    if (text.isEmpty || text.startsWith('{')) {
      if (lines.isNotEmpty && lines.last.isNotEmpty) lines.add('');
      continue;
    }
    final words = [for (final m in _words.allMatches(text)) m.group(0)!];
    final letters = words.fold(0, (sum, w) => sum + w.length);
    final all = text.replaceAll(RegExp(r'\s'), '').length;
    if (letters < all * 0.75 ||
        words.length < 2 ||
        letters / words.length < 2.6 ||
        isChordLine(text)) {
      continue;
    }
    final read = text.replaceAll(RegExp(r'\s+'), ' ');
    // Voices that sing the same words.
    if (!lines.reversed.take(6).contains(read)) lines.add(read);
  }
  return lines.join('\n').trim();
}
