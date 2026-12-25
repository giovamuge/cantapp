import 'package:song_format/song_format.dart';
import 'package:test/test.dart';

void main() {
  group('completeChords', () {
    test('a verse is played like the one before', () {
      final done = completeChords(
        '[Do]Ci vediamo sul [Sol]ponte\nquando [La-]torna la [Fa]sera\n\n'
        'Ti saluto dal monte\nquando canta la schiera',
      );
      expect(
        done.body.split('\n\n').last,
        '[Do]Ti saluto dal [Sol]monte\nquando [La-]canta la [Fa]schiera',
      );
      expect(done.proposed, hasLength(4));
      for (final at in done.proposed) {
        expect(done.body[at], '[');
      }
    });

    test('the chorus comes from the chorus, never from a verse', () {
      final done = completeChords(
        'Rit.\n[Re]Canta con me\n\n1. [Do]Prima strofa qui\n\n'
        '2. Altra strofa qui\n\nRit.\nCanta con me',
      );
      expect(done.body, contains('2. [Do]Altra strofa qui'));
      expect(done.body, endsWith('Rit.\n[Re]Canta con me'));
      const alone = 'Rit.\nCanta con me\n\nStrofa\n[Do]Prima strofa qui';
      expect(completeChords(alone).body, alone);
    });

    test('the second half of a stanza is played like the first', () {
      final done = completeChords(
        '[Do]uno due tre\n[Sol]due tre quattro\nsei dieci re\notto nove sette',
      );
      expect(done.body, contains('[Do]sei dieci re\n[Sol]otto nove sette'));
    });

    test('what is written stays as it is', () {
      const song = '[Do]Una riga [Sol]qui\n\n[Fa]Altra riga qui';
      expect(completeChords(song).body, song);
      expect(completeChords(song).proposed, isEmpty);
      const words = 'Una riga qui\n\nAltra riga qui';
      expect(completeChords(words).proposed, isEmpty);
    });

    test('notes for who plays get no chords', () {
      const song = '[Do]Una riga qui\n\n(Intreccio)\n\nRE- SOL DO (2 volte)';
      expect(completeChords(song).body, song);
    });

    test('a chord after the last word stays after it', () {
      final done = completeChords('[Do]Una riga qui [Sol]\n\nAltra riga qui');
      expect(done.body, endsWith('[Do]Altra riga qui [Sol]'));
    });
  });
}
