import 'package:flutter_test/flutter_test.dart';
import 'package:import_repository/src/song_categories.dart';
import 'package:import_repository/src/song_splitter.dart';
import 'package:songbook_reader/songbook_reader.dart';

ExtractedLine _line(String text, int page, {double size = 10}) =>
    ExtractedLine(text, page: page, size: size);

const _titles = [
  'Il ponte', 'La riva', 'Verso il monte', 'Barca lenta', 'Ultima luce', //
  'Sotto le stelle', 'Neve chiara', 'Voce amica', 'Passo dopo passo',
  'Campo aperto', 'Pane buono', 'Acqua viva',
];

void main() {
  test('an index tells what songs are for', () {
    final songs = splitLines([
      _line('INDICE TEMATICO', 1, size: 14),
      _line("CANTI D'INGRESSO", 1),
      for (var i = 0; i < 6; i++) _line('${i + 1}. ${_titles[i]}', 1),
      _line('CANTI DI AVVENTO/NATALE', 1),
      for (var i = 6; i < 12; i++) _line('${i + 1}. ${_titles[i]}', 1),
      for (final (i, title) in _titles.indexed) ...[
        _line('${i + 1}. $title', i + 2, size: 14),
        for (var n = 0; n < 5; n++) _line('Parole del canto $i riga $n', i + 2),
      ],
    ], fallbackTitle: 'Libretto');
    expect(songs, hasLength(12));
    expect(songs.first.categories, ['Ingresso']);
    expect(songs.last.categories, ['Avvento/Natale']);
  });

  test('headings become names', () {
    expect(categoryName("CANTI D'OFFERTORIO"), 'Offertorio');
    expect(categoryName('CANTI MARIANI'), 'Mariani');
    expect(categoryName('Canti per la Quaresima'), 'Quaresima');
    expect(categoryName("SIGNORE PIETA'"), 'Kyrie');
    expect(categoryName('--'), isNull);
  });

  test('without an index, what is beside the title or the title itself', () {
    final book = BookCategories.of(const []);
    expect(
      book.categoriesOf(
        title: 'Il ponte',
        page: 1,
        opening: ["Il ponte   Canto d'ingresso"],
      ),
      ['Ingresso'],
    );
    expect(book.categoriesOf(title: 'Alleluia (Taizé)', page: 1), ['Alleluia']);
    expect(book.categoriesOf(title: 'Santo subito', page: 1), isEmpty);
  });
}
