import 'package:song_format/song_format.dart';
import 'package:test/test.dart';

void main() {
  group(SongDocument, () {
    test('parses chorus, directives and segments', () {
      final doc = SongDocument.parse(
        '{title: Santo}\n{key: G}\n{soc}\n[G]Santo, [D]santo\n{eoc}\nOsanna',
      );
      expect(doc.title, 'Santo');
      expect(doc.key, 'G');
      final first = doc.lines.first as LyricLine;
      expect(first.inChorus, isTrue);
      expect(first.segments.map((s) => (s.chord, s.text)), [
        ('G', 'Santo, '),
        ('D', 'santo'),
      ]);
      expect(doc.plainText, 'Santo, santo\n\nOsanna');
    });

    test('sung lines skip blanks, labels and chord-only lines', () {
      final doc = SongDocument.parse(
        '{c: Strofa}\n[G] [D]\n[G]Prima riga\n\nSeconda [D]riga',
      );
      expect(doc.sungLines.values.map((words) => words.trim()), [
        'Prima riga',
        'Seconda riga',
      ]);
    });
  });
}
