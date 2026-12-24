import 'package:song_format/song_format.dart';
import 'package:test/test.dart';

void main() {
  group('chord lines', () {
    test('detects chord lines but not Italian lyrics', () {
      expect(isChordLine('Do      Sol     Lam   Fa'), isTrue);
      expect(isChordLine('  G   D/F#   Em'), isTrue);
      expect(isChordLine('La mia anima canta'), isFalse);
      expect(isChordLine('E sia'), isFalse);
      expect(isChordLine('Mi'), isFalse);
    });

    test('merges chords over lyrics into ChordPro', () {
      const text = 'Do        Sol\nAlleluia, alleluia\nLam   Fa\n\nRit.\nSanto';
      final out = chordsOverLyricsToChordPro(text);
      expect(out.split('\n').first, '[Do]Alleluia, [Sol]alleluia');
      expect(out, contains('[Lam] [Fa]'));
      expect(out, contains('{c: Rit.}'));
    });
  });
}
