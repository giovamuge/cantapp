import 'package:song_format/song_format.dart';
import 'package:test/test.dart';

void main() {
  group(GuitarShape, () {
    test('guitar shapes', () {
      expect(guitarShapeFor(Chord.tryParse('C')!).frets, [-1, 3, 2, 0, 1, 0]);
      expect(guitarShapeFor(Chord.tryParse('F')!).frets, [1, 3, 3, 2, 1, 1]);
      expect(guitarShapeFor(Chord.tryParse('Sib')!).frets, [-1, 1, 3, 3, 3, 1]);
      expect(guitarShapeFor(Chord.tryParse('C9')!).simplified, isTrue);
    });
  });
}
