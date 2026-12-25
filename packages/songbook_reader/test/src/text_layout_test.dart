import 'package:flutter_test/flutter_test.dart';
import 'package:songbook_reader/songbook_reader.dart';

void main() {
  group('layoutPage', () {
    test('puts a chord on the word it is written above', () {
      // "G" above the "w" of "Two words" (char width 10).
      final words = [
        const PositionedWord('G', 40, 0, 50, 10),
        const PositionedWord('Two', 0, 12, 30, 22),
        const PositionedWord('words', 40, 12, 90, 22),
      ];
      final lines = layoutPage(words, 1);
      expect(lines.map((l) => l.text), ['Two [G]words']);
    });

    /// Rows [step] apart, of which those in [breaks] have [extra] above.
    List<String> page(
      List<String> rows, {
      required double step,
      required double extra,
      required Set<int> breaks,
      double wobble = 0,
    }) {
      var y = 0.0;
      final words = <PositionedWord>[];
      for (final (i, row) in rows.indexed) {
        if (i > 0) y += step + (breaks.contains(i) ? extra : 0);
        final shake = i.isEven ? wobble : -wobble;
        for (final m in RegExp(r'\S+').allMatches(row)) {
          words.add(
            PositionedWord(
              m[0]!,
              m.start * 5.0,
              y + shake,
              m.end * 5.0,
              y + 10 + shake,
            ),
          );
        }
      }
      return [for (final l in layoutPage(words, 1)) l.text.trim()];
    }

    const verses = ['uno', 'due', 'tre', 'quattro', 'cinque', 'sei'];

    test('a small space between verses is seen', () {
      // Less than a line: 14 points a line, 6 more between verses.
      expect(page(verses, step: 14, extra: 6, breaks: {3}), [
        'uno', 'due', 'tre', '', 'quattro', 'cinque', 'sei', //
      ]);
    });

    test('widely spaced lines are one verse', () {
      expect(page(verses, step: 24, extra: 0, breaks: {}), verses);
      expect(page(verses, step: 24, extra: 14, breaks: {4}), [
        'uno', 'due', 'tre', 'quattro', '', 'cinque', 'sei', //
      ]);
    });

    test('a photo is never quite straight', () {
      expect(page(verses, step: 15, extra: 9, breaks: {2, 4}, wobble: 0.8), [
        'uno',
        'due',
        '',
        'tre',
        'quattro',
        '',
        'cinque',
        'sei',
      ]);
    });

    test('chords stay with their words, verses apart', () {
      expect(
        page(
          [
            for (var i = 0; i < 5; i++) ...['Do    Sol', 'riga $i canta'],
          ],
          step: 13,
          extra: 9,
          breaks: {4, 8},
        ),
        [
          '[Do]riga 0 [Sol]canta', '[Do]riga 1 [Sol]canta', '', //
          '[Do]riga 2 [Sol]canta', '[Do]riga 3 [Sol]canta', '',
          '[Do]riga 4 [Sol]canta',
        ],
      );
    });

    /// Words in a grid of letters 5 wide, as [page] does, at [left].
    List<PositionedWord> column(List<String> rows, {double left = 0}) => [
      for (final (i, row) in rows.indexed)
        for (final m in RegExp(r'\S+').allMatches(row))
          PositionedWord(
            m[0]!,
            left + m.start * 5.0,
            i * 14.0,
            left + m.end * 5.0,
            i * 14.0 + 10,
          ),
    ];

    test('a chord goes to the start of its syllable', () {
      final lines = layoutPage(
        column(['           Sol', 'cantiamo insieme']),
        1,
      );
      expect(lines.single.text, 'cantiamo in[Sol]sieme');
    });

    test('two columns are read one after the other', () {
      final left = [for (var i = 0; i < 8; i++) 'sinistra verso $i'];
      final right = [for (var i = 0; i < 8; i++) 'destra parola $i'];
      final lines = layoutPage([
        ...column(left),
        ...column(right, left: 200),
      ], 1);
      expect(
        [
          for (final l in lines)
            if (!l.isBlank) l.text.trim(),
        ],
        [...left, ...right],
      );
    });
  });
}
