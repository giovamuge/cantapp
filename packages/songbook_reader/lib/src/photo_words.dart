/// Sets straight what is read on a photo: a page is never quite level, and
/// chords would end up over the wrong line.
library;

import 'dart:math' as math;

import 'package:page_scanner/page_scanner.dart';
import 'package:songbook_reader/src/text_layout.dart';

/// How many quarters clockwise the page is turned: the way most of its lines
/// run.
int turnsOf(List<ReadLine> lines) {
  final ways = List<double>.filled(4, 0);
  for (final line in lines) {
    final (:angle, :length) = _run(line);
    // A lone sign says nothing: its box is as tall as it is wide.
    if (length > _height(line) * 2) {
      ways[(angle / (math.pi / 2)).round() % 4] += length;
    }
  }
  var best = 0;
  for (var i = 1; i < 4; i++) {
    if (ways[i] > ways[best]) best = i;
  }
  return best;
}

/// The words of [image] as on a level page.
List<PositionedWord> levelWords(ReadImage image) {
  final lean = _leanOf(image.lines);
  final cos = math.cos(lean);
  final sin = math.sin(lean);
  final centre = image.width / 2;
  final words = <PositionedWord>[];
  for (final line in image.lines) {
    // One height for the whole line: among close lines one is often taken as
    // slanted, and its box would cover the lines next to it.
    final half = _height(line) / 2;
    final start = _middle(line.topLeft, line.bottomLeft);
    final end = _middle(line.topRight, line.bottomRight);
    for (final word in line.words) {
      final x = (word.left + word.right) / 2;
      final along = end.x > start.x
          ? ((x - start.x) / (end.x - start.x)).clamp(0.0, 1.0)
          : 0.0;
      final y = start.y + (end.y - start.y) * along;
      final middle = y * cos - (x - centre) * sin;
      final across = centre + (x - centre) * cos + y * sin;
      final reach = (word.right - word.left) / 2;
      words.add(
        PositionedWord(
          latin(word.text),
          across - reach,
          middle - half,
          across + reach,
          middle + half,
        ),
      );
    }
  }
  return words;
}

/// How much the page leans, in radians: what most of its lines do.
double _leanOf(List<ReadLine> lines) {
  final runs = [
    for (final line in lines)
      if (_run(line) case final run when run.angle.abs() < 0.35) run,
  ]..sort((a, b) => a.angle.compareTo(b.angle));
  var rest = runs.fold<double>(0, (sum, run) => sum + run.length) / 2;
  for (final run in runs) {
    rest -= run.length;
    if (rest <= 0) return run.angle;
  }
  return 0;
}

({double angle, double length}) _run(ReadLine line) {
  final x = line.bottomRight.x - line.bottomLeft.x;
  final y = line.bottomRight.y - line.bottomLeft.y;
  return (angle: math.atan2(y, x), length: math.sqrt(x * x + y * y));
}

double _height(ReadLine line) {
  final x = line.topLeft.x - line.bottomLeft.x;
  final y = line.topLeft.y - line.bottomLeft.y;
  return math.sqrt(x * x + y * y);
}

ReadPoint _middle(ReadPoint a, ReadPoint b) =>
    (x: (a.x + b.x) / 2, y: (a.y + b.y) / 2);
