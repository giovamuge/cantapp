import 'package:song_format/song_format.dart';
import 'package:test/test.dart';

void main() {
  List<(int, String)> read(String line) => [
    ...?readChordLine(line)?.map((c) => (c.column, c.name)),
  ];

  group('readChordLine', () {
    test('keeps every chord in its column', () {
      expect(read('Do    Sol7   la-'), [(0, 'Do'), (6, 'Sol7'), (13, 'la-')]);
    });

    test('reads chords printed without a space', () {
      expect(read('SolLa-').map((c) => c.$2), ['Sol', 'La-']);
    });

    test('a minus apart is a minor', () {
      expect(read('Re -   Fa # -').map((c) => c.$2), ['Re-', 'Fa#-']);
    });

    test('words are not chords', () {
      for (final line in ['La notte si fa sera', 'Si', 'E', 'sol levante']) {
        expect(isChordLine('$line canta'), isFalse, reason: line);
      }
    });
  });
}
