import 'package:song_format/song_format.dart';
import 'package:test/test.dart';

void main() {
  const body = '{c: Rit.}\n[G]Santo il\n\nal[D]leluia [C]';

  SourceWord word(String text) =>
      sourceLines(body)
          .expand((line) => line.words)
          .firstWhere((word) => word.text == text);

  test('finds every word, its chord and the labels', () {
    final lines = sourceLines(body);
    expect(lines.first.label, 'Rit.');
    expect(lines[1].words, const [
      SourceWord(start: 10, text: 'Santo', chord: 'G'),
      SourceWord(start: 19, text: 'il'),
    ]);
    expect(lines[2], const SourceLine());
    expect(
      [for (final w in lines[3].words) (w.text, w.chord, w.joined)],
      [('al', null, false), ('leluia', 'D', true), ('', 'C', false)],
    );
  });

  test('puts, changes and removes a chord where the word is', () {
    expect(placeChord(body, word('il'), 'Am'), contains('[G]Santo [Am]il'));
    expect(placeChord(body, word('Santo'), 'Em7'), contains('[Em7]Santo il'));
    expect(placeChord(body, word('leluia'), null), contains('alleluia [C]'));
  });

  test('brackets that hold no chord are words', () {
    final words = sourceLines('[una nota molto molto lunga] fine').single.words;
    expect(
      words.map((w) => w.text).join(' '),
      '[una nota molto molto lunga] fine',
    );
  });

  test('moves written chords only when there are some', () {
    expect(
      placeWrittenChords('Do    Sol\nSanto santo'),
      '[Do]Santo [Sol]santo',
    );
    expect(placeWrittenChords('Santo   santo'), 'Santo   santo');
  });
}
