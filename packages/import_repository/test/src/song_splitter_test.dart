import 'package:flutter_test/flutter_test.dart';
import 'package:import_repository/src/models/models.dart';
import 'package:import_repository/src/song_splitter.dart';
import 'package:songbook_reader/songbook_reader.dart';

void main() {
  group('song splitter', () {
    test('splits by larger font and reads number and author', () {
      final lines = [
        const ExtractedLine('12. SANTO', size: 16, page: 1),
        const ExtractedLine('(testo e musica: M. Frisina)', size: 9, page: 1),
        const ExtractedLine('Do       Sol', size: 10, page: 1),
        const ExtractedLine('Santo, santo', size: 10, page: 1),
        const ExtractedLine('Il Signore è con noi', size: 16, page: 2),
        const ExtractedLine('Lam', size: 10, page: 2),
        const ExtractedLine('Cantate', size: 10, page: 2),
        const ExtractedLine('Laudate', size: 10, page: 2),
      ];
      final songs = splitLines(lines, fallbackTitle: 'x');
      expect(songs, hasLength(2));
      expect(songs[0].title, 'Santo');
      expect(songs[0].number, '12');
      expect(songs[0].artist, 'testo e musica: M. Frisina');
      expect(songs[0].body, '[Do]Santo, sa[Sol]nto');
      expect(songs[1].title, 'Il Signore è con noi');
      expect(songs[1].pageStart, 2);
    });

    test('splits plain text by upper-case titles', () {
      const text = 'GLORIA\nGloria a Dio\n\nALLELUIA\nAlleluia, alleluia\n';
      final songs = splitText(text, fallbackTitle: 'x');
      expect(songs.map((s) => s.title), ['Gloria', 'Alleluia']);
    });

    test('ChordPro files keep their metadata', () {
      final songs = splitText(
        '{title: A}\n[C]uno\n{ns}\n{t: B}\n{artist: Z}\n[G]due',
        fallbackTitle: 'x',
      );
      expect(songs.map((s) => (s.title, s.artist, s.body)), [
        ('A', null, '[C]uno'),
        ('B', 'Z', '[G]due'),
      ]);
    });
  });

  test('running heads are dropped, repeated chords and refrains are kept', () {
    final songs = splitLines([
      for (var page = 1; page <= 4; page++) ...[
        ExtractedLine('Canti del coro', page: page),
        ExtractedLine('$page. BRANO ${'ABCD'[page - 1]}', page: page),
        ExtractedLine('', page: page),
        ExtractedLine('Mim         Sol', page: page),
        ExtractedLine('Canta con noi fratello', page: page),
        ExtractedLine('Strofa numero $page', page: page),
      ],
    ], fallbackTitle: 'x');
    expect(songs, hasLength(4));
    for (final s in songs) {
      expect(s.body, startsWith('[Mim]Canta con '));
      expect(s.body, isNot(contains('Canti del coro')));
    }
  });

  test('small chords do not make the lyrics look like titles', () {
    final songs = splitLines([
      const ExtractedLine('Neve leggera', size: 60, page: 1),
      for (var i = 0; i < 4; i++) ...[
        const ExtractedLine('Sol    Re', size: 32, page: 1),
        const ExtractedLine('Sol', size: 32, page: 1),
        ExtractedLine('Cade piano sui tetti $i', size: 42, page: 1),
      ],
    ], fallbackTitle: 'x');
    expect(songs.single.title, 'Neve leggera');
  });

  test('a numbered title read a little smaller is still a title', () {
    final songs = splitLines([
      for (final (i, size) in const [(1, 56.0), (2, 64.0)]) ...[
        ExtractedLine('$i. Brano numero $i', size: size, page: 1),
        const ExtractedLine('', page: 1),
        for (var v = 0; v < 3; v++)
          ExtractedLine('Una riga di testo $v', size: 47, page: 1),
        const ExtractedLine('', page: 1),
      ],
    ], fallbackTitle: 'x');
    expect(songs.map((s) => s.number), ['1', '2']);
  });

  group('a chorus set back from the margin', () {
    String bodyOf(List<String> rows) => splitLines([
      const ExtractedLine('Titolo', size: 20, page: 1),
      const ExtractedLine('', page: 1),
      for (final row in rows) ExtractedLine(row, size: 10, page: 1),
    ], fallbackTitle: 'x').single.body;

    test('is marked', () {
      expect(
        bodyOf([
          'Una strofa',
          'vai',
          '',
          '     Alleluia',
          '     oggi',
          '',
          'Due',
        ]),
        'Una strofa\nvai\n\n{soc}\nAlleluia\noggi\n{eoc}\n\nDue',
      );
    });

    test('is not seen in centred words or where parts have a name', () {
      expect(
        bodyOf(['  Una strofa', 'molto lunga vai', '', '     Alleluia']),
        isNot(contains('{soc}')),
      );
      expect(
        bodyOf(['Strofa', 'vai', '', 'Rit.', '    Alleluia']),
        isNot(contains('{soc}')),
      );
    });
  });

  group('titles', () {
    List<ExtractedLine> verses(int page) => [
      ExtractedLine('', page: page),
      for (var v = 0; v < 6; v++)
        ExtractedLine('parole del verso $v', size: 10, page: page),
    ];

    test('the numbers may come after them', () {
      final songs = splitLines([
        for (var i = 1; i <= 4; i++) ...[
          ExtractedLine('CANTO ${'ABCD'[i - 1]}      $i', size: 10, page: i),
          ...verses(i),
        ],
      ], fallbackTitle: 'x');
      expect(songs.map((s) => (s.number, s.title)), [
        ('1', 'Canto a'),
        ('2', 'Canto b'),
        ('3', 'Canto c'),
        ('4', 'Canto d'),
      ]);
    });

    test('numbered verses are not songs', () {
      final songs = splitLines([
        const ExtractedLine('Il mattino', size: 18, page: 1),
        for (var i = 1; i <= 4; i++) ...[
          const ExtractedLine('', page: 1),
          ExtractedLine('$i. Si alza la luce', size: 10, page: 1),
          const ExtractedLine('sopra la collina', size: 10, page: 1),
        ],
      ], fallbackTitle: 'x');
      expect(songs.single.title, 'Il mattino');
    });

    test('a file called like its song is one song', () {
      final songs = splitLines([
        for (var i = 1; i <= 4; i++) ...[
          ExtractedLine('Il mattino - $i', size: 18, page: i),
          ...verses(i),
        ],
      ], fallbackTitle: 'Il mattino (Sol)');
      expect(songs.single.title, 'Il mattino');
      expect(songs.single.pageEnd, 4);
    });

    test('the index of the book is not a song', () {
      final songs = splitLines([
        for (var i = 1; i <= 10; i++)
          ExtractedLine(
            'Canto numero ${'ABCDEFGHIL'[i - 1]} ..... $i',
            page: 1,
          ),
        for (var i = 1; i <= 10; i++) ...[
          ExtractedLine(
            '$i. CANTO ${'ABCDEFGHIL'[i - 1]}',
            size: 16,
            page: i + 1,
          ),
          ...verses(i + 1),
        ],
      ], fallbackTitle: 'x');
      expect(songs, hasLength(10));
      expect(songs.first.pageStart, 2);
    });
  });

  group('songs written in other ways', () {
    const one = 'Cammino sulla strada nuova';
    const two = 'e porto il pane alla mia casa';
    SongDraft song(String text) =>
        splitText('CAMMINO\n\n$text', fallbackTitle: 'x').single;

    test('chords in round brackets among the words', () {
      expect(
        song('(Do)Cammino sulla (Sol)strada\ne porto il (La-)pane').body,
        '[Do]Cammino sulla [Sol]strada\ne porto il [La-]pane',
      );
      // An echo is no chord.
      expect(song('$one (la)\n$two').body, '$one (la)\n$two');
    });

    test('chords at the right of every line stay after it', () {
      expect(
        song('$one     Do Sol\n$two   La- Fa\n$one     Do Sol').body,
        '$one [Do] [Sol]\n$two [La-] [Fa]\n$one [Do] [Sol]',
      );
    });

    test('key, capo and time are notes, and the key is the written one', () {
      final draft = song(
        'Tonalità: Re\nCapo 2\nTempo: 4/4\n\nDo     Sol\n$one\n$two',
      );
      expect(draft.songKey, 'D');
      expect(draft.body, startsWith('{c: Tonalità: Re}\n{c: Capo 2}\n'));
      expect(song('$one\nTempo di gioia e di festa').body, contains('\nTempo'));
    });

    test('German names become the ones the app shows', () {
      final body = song('G        B       Hm      H7/F#\n$one, $two').body;
      expect(body, contains('[Bb]'));
      expect(body, contains('[Bm]'));
      expect(body, contains('[B7/F#]'));
      expect(body, isNot(contains('H')));
    });

    test('joined letters are typed ones', () {
      expect(
        song('il ﬁglio dell’u\u00ADniverso').body,
        'il figlio dell’universo',
      );
    });

    test('a song that goes on is one, and no line of it is lost', () {
      final songs = splitText(
        '1. CAMMINO\n\n$one\n$two\n\f1. CAMMINO (segue)\n\n$one ancora\n$two\n'
        '\f2. ALTRO\n\n$one\ne poi\n\f3. TERZO\n\n$one\ne qui',
        fallbackTitle: 'x',
      );
      expect(songs.map((s) => s.title), ['Cammino', 'Altro', 'Terzo']);
      expect(songs.first.body, startsWith('$one\n$two\n'));
      expect(songs.first.body, endsWith('$one ancora\n$two'));
      expect(songs.first.pageEnd, 2);
    });

    test('some pages of a book are as many songs', () {
      final songs = splitText(
        '19. CAMMINO\n\n$one\n$two\f58. INVoCHIAMO\n\n$two\n$one'
        '\f118. TERZO CANTO\n\n$one\n$one',
        fallbackTitle: 'x',
      );
      expect(songs.map((s) => s.number), ['19', '58', '118']);
      // Verses with a number are not.
      expect(
        splitText(
          'CAMMINO\n\n1. $one\n$two\f2. $two\n$one\f3. $one\n$two',
          fallbackTitle: 'x',
        ),
        hasLength(1),
      );
    });

    test('two songs on one page follow each other from any number', () {
      final songs = splitText(
        '11. CAMMINO\n\n$one\n$two\n\n12. ALTRO CANTO\n\n$two\n$one',
        fallbackTitle: 'x',
      );
      expect(songs.map((s) => s.number), ['11', '12']);
    });
  });

  test('"Rit." after a verse calls the chorus back', () {
    final body = splitLines([
      const ExtractedLine('Titolo', size: 20, page: 1),
      const ExtractedLine('', page: 1),
      const ExtractedLine('Apri la finestra.   RIT.', size: 10, page: 1),
    ], fallbackTitle: 'x').single.body;
    expect(body, 'Apri la finestra.\n{chorus: RIT.}');
  });
}
