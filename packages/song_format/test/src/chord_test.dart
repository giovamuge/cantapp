import 'package:song_format/song_format.dart';
import 'package:test/test.dart';

void main() {
  group(Chord, () {
    test('parses English and Italian notation', () {
      expect(
        Chord.tryParse('C#m7/G#'),
        const Chord(root: 1, suffix: 'm7', bass: 8),
      );
      expect(Chord.tryParse('Sol7'), const Chord(root: 7, suffix: '7'));
      expect(Chord.tryParse('Re-'), const Chord(root: 2, suffix: 'm'));
      expect(Chord.tryParse('Sib'), const Chord(root: 10, suffix: ''));
      expect(Chord.tryParse('Fa#m'), const Chord(root: 6, suffix: 'm'));
      expect(Chord.tryParse('Asus4'), const Chord(root: 9, suffix: 'sus4'));
    });

    test('reads the German H and changes written after the number', () {
      expect(Chord.tryParse('Hm7'), const Chord(root: 11, suffix: 'm7'));
      for (final name in ['La-7/5b', 'Do7/9b', 'Dm(maj7)', 'Am7b5']) {
        expect(Chord.tryParse(name), isNotNull, reason: name);
      }
    });

    test('rejects words', () {
      for (final w in [
        'Solo',
        'Mia',
        'Cosa',
        'Dove',
        'Signore',
        'Amen',
        'Bello',
        'Lode',
      ]) {
        expect(Chord.tryParse(w), isNull, reason: w);
      }
    });

    test('transposes and formats', () {
      final c = Chord.tryParse('Am')!.transpose(3);
      expect(c.format(Notation.english, preferFlats: false), 'Cm');
      expect(c.format(Notation.italian, preferFlats: false), 'Do-');
      expect(
        Chord.tryParse('G')!
            .transpose(3)
            .format(Notation.italian, preferFlats: true),
        'Sib',
      );
      expect(normalizeTranspose(11), -1);
    });

    test('estimates key', () {
      final chords = [
        'G',
        'D',
        'Em',
        'C',
        'G',
      ].map((c) => Chord.tryParse(c)!).toList();
      expect(estimateKey(chords), (root: 7, minor: false));
    });
  });
}
