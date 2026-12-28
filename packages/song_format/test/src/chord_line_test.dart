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

    test('a quality apart belongs to its chord, a count does not', () {
      expect(read('Do min  Sol 7   La 7 sus4').map((c) => c.$2), [
        'Domin', 'Sol7', 'La7sus4', //
      ]);
      expect(read('Do     Sol 2 volte').map((c) => c.$2), ['Do', 'Sol']);
    });

    test('bars and names set apart what could be words', () {
      expect(read('|Do / / /|Sol / / /| x2').map((c) => c.$2), ['Do', 'Sol']);
      expect(isChordLine('La Mi'), isFalse);
      expect(readChordLine('La Mi', named: true), hasLength(2));
      expect(read('SI_FA#_SI SOL#-7').map((c) => c.$2), [
        'SI', 'FA#', 'SI', 'SOL#-7', //
      ]);
    });

    test('words are not chords', () {
      for (final line in ['La notte si fa sera', 'Si', 'E', 'sol levante']) {
        expect(isChordLine('$line canta'), isFalse, reason: line);
      }
    });
  });
}
