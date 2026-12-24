import 'package:flutter_test/flutter_test.dart';
import 'package:voice_repository/voice_repository.dart';

void main() {
  group(LyricsTracker, () {
    const song = [
      'Apri piano la finestra', // 0
      'entra il sole del mattino', // 1
      'Canta con noi la strada', // 2: chorus
      'corre leggera nel vento', // 3
      'Dorme ancora la città', // 4
      'sotto un velo di nebbia', // 5
      'Canta con noi la strada', // 6: chorus
      'corre leggera nel vento', // 7
    ];

    /// The line after each of the texts, as they come from the recognizer.
    List<int> follow(List<String> heard, {int start = 0}) {
      final tracker = LyricsTracker(song, start: start);
      return [for (final text in heard) (tracker..hear(text)).line];
    }

    test('goes line by line, ready for the next as one ends', () {
      expect(
        follow([
          'apri',
          'apri piano la',
          'apri piano la finestra',
          'apri piano la finestra entra il sole',
          'apri piano la finestra entra il sole del mattino',
        ]),
        [0, 0, 1, 1, 2],
      );
    });

    test('forgives words heard wrong, missed or added', () {
      expect(follow(['a pri piano una finestre', 'e entra sole mattina']), [
        1,
        2,
      ]);
    });

    test('other words do not move it', () {
      expect(follow(['aspetta un attimo ragazzi', 'il', 'buonasera a tutti']), [
        0,
        0,
        0,
      ]);
    });

    test('the chorus is the nearest one', () {
      expect(follow(['canta con noi la strada'], start: 2), [3]);
      expect(follow(['canta con noi la strada'], start: 5), [7]);
    });

    test('goes back when a verse is sung again', () {
      expect(follow(['apri piano la finestra'], start: 5), [1]);
    });

    test('hearing the same words again changes nothing', () {
      expect(follow(['apri piano la', 'apri piano la', 'apri piano']), [
        0,
        0,
        0,
      ]);
    });

    test('stays on the last line', () {
      expect(follow(['corre leggera nel vento'], start: 7), [7]);
    });

    test('a song without words is no trouble', () {
      expect(LyricsTracker(const []).hear('ciao'), isFalse);
    });
  });
}
