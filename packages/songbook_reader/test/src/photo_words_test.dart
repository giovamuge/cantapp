import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:page_scanner/page_scanner.dart';
import 'package:songbook_reader/songbook_reader.dart';

/// A page of 1000 by 1400 with [rows], turned by [angle] around its centre.
ReadImage photo(List<String> rows, {double angle = 0}) {
  final sin = math.sin(angle);
  final cos = math.cos(angle);
  ReadPoint at(double x, double y) => (
    x: 500 + (x - 500) * cos - (y - 700) * sin,
    y: 700 + (x - 500) * sin + (y - 700) * cos,
  );
  return (
    width: 1000,
    height: 1400,
    lines: [
      for (final (i, row) in rows.indexed)
        ReadLine(
          topLeft: at(100, 100 + i * 40),
          topRight: at(100 + row.length * 20, 100 + i * 40),
          bottomRight: at(100 + row.length * 20, 130 + i * 40),
          bottomLeft: at(100, 130 + i * 40),
          words: [
            for (final m in RegExp(r'\S+').allMatches(row))
              (
                text: m[0]!,
                left: at(100 + m.start * 20, 115 + i * 40).x,
                right: at(100 + m.end * 20, 115 + i * 40).x,
              ),
          ],
        ),
    ],
  );
}

void main() {
  const rows = [
    'Do          Sol            La-',
    'Cammino sulla strada nuova stasera',
    'Fa          Do             Sol',
    'e porto il pane alla mia casa',
  ];
  List<String> read(ReadImage image) => [
    for (final line in layoutPage(levelWords(image), 1, scanned: true))
      line.text.trim(),
  ];

  test('a leaning photo reads as a straight one', () {
    final straight = read(photo(rows));
    expect(straight, hasLength(2));
    expect(straight.first, startsWith('[Do]Cammino'));
    for (final degrees in [-8, -3, 3, 8]) {
      expect(read(photo(rows, angle: degrees * math.pi / 180)), straight);
    }
  });

  test('knows which way a page is turned', () {
    for (var turns = 0; turns < 4; turns++) {
      final image = photo(rows, angle: turns * math.pi / 2 + 0.05);
      expect(turnsOf(image.lines), turns);
    }
    expect(turnsOf(const []), 0);
  });
}
