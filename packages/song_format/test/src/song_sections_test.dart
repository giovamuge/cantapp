import 'package:song_format/song_format.dart';
import 'package:test/test.dart';

/// The song as a list: "chorus: first line" for every part, labels between
/// angle brackets.
List<String> parts(String text) {
  final result = <String>[];
  var opened = true;
  for (final line in SongDocument.parse(text).lines) {
    switch (line) {
      case BlankLine():
        opened = true;
      case CommentLine(:final text):
        result.add('<$text>');
        opened = true;
      case LyricLine(:final plainText, :final section):
        if (opened) result.add('${section?.name}: ${plainText.trim()}');
        opened = false;
    }
  }
  return result;
}

void main() {
  group('written names', () {
    test('name the lines below, with or without space around', () {
      expect(parts('Prima strofa\nvai\nRit.\nAlleluia\noggi\n\nAltra strofa'), [
        'null: Prima strofa',
        '<Rit.>',
        'chorus: Alleluia',
        'null: Altra strofa',
      ]);
      expect(parts('RITORNELLO:\n\nAlleluia\n\nBridge\nPonte tra noi'), [
        '<RITORNELLO>',
        'chorus: Alleluia',
        '<Bridge>',
        'bridge: Ponte tra noi',
      ]);
    });

    test('are found on the line of the words, chords kept', () {
      final doc = SongDocument.parse('[G]Rit. Allelu[D]ia, amen\n\nStrofa');
      expect((doc.lines[0] as CommentLine).text, 'Rit.');
      final words = doc.lines[1] as LyricLine;
      expect(words.inChorus, isTrue);
      expect(words.segments.map((s) => (s.chord, s.text)), [
        ('G', 'Allelu'),
        ('D', 'ia, amen'),
      ]);
      expect(parts('R. Alleluia'), ['<R.>', 'chorus: Alleluia']);
      expect(parts('RIT Alleluia'), ['<RIT>', 'chorus: Alleluia']);
    });

    test('of web pages are not taken for chords', () {
      expect(parts('[Verse 1]\n[G]Uno\n\n[Chorus]\n[C]Due'), [
        '<Verse 1>',
        'verse: Uno',
        '<Chorus>',
        'chorus: Due',
      ]);
    });

    test('alone after a verse only recall the chorus', () {
      expect(
        parts('Rit.\nAlleluia\n\n1. Uno\n\nRit.\n\nDue senza numero\n\nRit.'),
        [
          '<Rit.>',
          'chorus: Alleluia',
          'verse: 1. Uno',
          '<Rit.>',
          'null: Due senza numero',
          '<Rit.>',
        ],
      );
    });

    test('are not looked for inside the words', () {
      for (final line in [
        'Ritornello di una vita',
        'Ponte di pace',
        'Versa il vino nuovo',
        'Ref mio, dove sei',
        'Re di gloria',
        'Strada che va',
        'Coro degli angeli, canta',
      ]) {
        expect(parts(line), ['null: $line']);
      }
    });
  });

  group('a chorus nobody names', () {
    test('comes back', () {
      expect(
        parts(
          'Uno due tre\nquattro\n\nAlleluia, alleluia\nal Signore\n\n'
          'Cinque sei\nsette\n\n[C]Alleluia alleluia!\nal [G]Signore',
        ),
        [
          'null: Uno due tre',
          'chorus: Alleluia, alleluia',
          'null: Cinque sei',
          'chorus: Alleluia alleluia!',
        ],
      );
    });

    test('is in capitals among other verses', () {
      expect(
        parts('Una strofa\n\nCANTATE AL SIGNORE\nUN CANTO NUOVO\n\nAltra'),
        ['null: Una strofa', 'chorus: CANTATE AL SIGNORE', 'null: Altra'],
      );
      expect(parts('TUTTO IN CAPITALI\n\nANCHE QUESTO QUI'), [
        'null: TUTTO IN CAPITALI',
        'null: ANCHE QUESTO QUI',
      ]);
    });

    test('is the one without a number', () {
      expect(parts('Santo santo\n\n1. Uno\n\n2. Due\n\n3. Tre'), [
        'chorus: Santo santo',
        'verse: 1. Uno',
        'verse: 2. Due',
        'verse: 3. Tre',
      ]);
    });

    test('is not made up', () {
      expect(parts('Prima\nriga\n\nSeconda\nriga\n\nTerza\nriga'), [
        'null: Prima',
        'null: Seconda',
        'null: Terza',
      ]);
    });

    test('is recognized again after it was named once', () {
      expect(
        parts('Rit.\nAlleluia al Signore\n\nIntanto\n\nAlleluia al Signore'),
        [
          '<Rit.>',
          'chorus: Alleluia al Signore',
          'null: Intanto',
          'chorus: Alleluia al Signore',
        ],
      );
    });
  });

  test('ChordPro says it its own way', () {
    expect(
      parts(
        '{sov: Strofa 1}\nUno\n{eov}\n{soc}\nDue\n\nancora\n{eoc}\n'
        '{sob}\nTre\n{eob}',
      ),
      [
        '<Strofa 1>',
        'verse: Uno',
        'chorus: Due',
        'chorus: ancora',
        'bridge: Tre',
      ],
    );
  });

  test('a row of chords after its name', () {
    expect(
      chordsOverLyricsToChordPro('Intro: Do  Sol  Lam\n\nCanto'),
      '{c: Intro}\n[Do] [Sol] [Lam]\n\nCanto',
    );
  });

  test('the chord editor sees the names too', () {
    expect(sourceLines('Rit.\nAlleluia').first.label, 'Rit.');
    expect(sourceLines('[Chorus]\nAlleluia').first.label, 'Chorus');
  });
}
