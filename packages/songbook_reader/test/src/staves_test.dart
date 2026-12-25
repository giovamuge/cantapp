import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:songbook_reader/songbook_reader.dart';

/// A white page with lines at the given heights.
Uint8List _page(Iterable<int> lines, {double lean = 0, int light = 0}) {
  final pixels = Uint8List(1000 * 1400)..fillRange(0, 1000 * 1400, 255);
  for (final y in lines) {
    for (var x = 80; x < 920; x++) {
      pixels[(y + (x * lean).round()) * 1000 + x] = light;
    }
  }
  return pixels;
}

PageLook _look(Uint8List pixels) =>
    PageLook.of(pixels, width: 1000, height: 1400, stride: 1000);

Iterable<int> _staff(int top) => [for (var i = 0; i < 5; i++) top + i * 10];

void main() {
  group('PageLook', () {
    test('finds the staves, and what is written around them', () {
      final look = _look(_page([..._staff(300), ..._staff(420)]));
      expect(look.staves, hasLength(2));
      expect(look.staves.first.top, closeTo(300 / 1400, 0.002));
      expect(look.staves.first.bottom, closeTo(340 / 1400, 0.002));
      expect(look.left, closeTo(0.08, 0.002));
      expect(look.isOnStaff(320 / 1400), isTrue);
      expect(look.isOnStaff(380 / 1400), isFalse);
      expect(look.isMusic(380 / 1400), isTrue);
      expect(look.isMusic(280 / 1400), isFalse);
      expect(look.isMusic(900 / 1400), isFalse);
    });

    test('finds them on a pale scan that leans', () {
      final look = _look(_page(_staff(300), lean: 0.02, light: 190));
      expect(look.staves, hasLength(1));
    });

    test('ruled paper, tables and frames are not music', () {
      expect(
        _look(_page([for (var y = 100; y < 1300; y += 20) y])).staves,
        isEmpty,
      );
      expect(_look(_page([100, 140, 900, 940])).staves, isEmpty);
    });
  });

  test('notes drawn as letters are not words', () {
    const look = PageLook(staves: [(top: 0.4, bottom: 0.5)]);
    final lines = layoutPage(
      const [
        PositionedWord('œœ', 10, 44, 30, 46),
        PositionedWord('Santo', 10, 60, 40, 68),
      ],
      1,
      height: 100,
      look: look,
    );
    expect(lines.single.text.trim(), 'Santo');
    expect(lines.single.isMusic, isTrue);
  });

  test('letters taken for another alphabet come back', () {
    expect(latin('Miь'), 'Mib');
  });
}
