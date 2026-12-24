import 'package:flutter_test/flutter_test.dart';
import 'package:import_repository/src/song_splitter.dart';
import 'package:songbook_reader/songbook_reader.dart';

const _music = PageLook(
  staves: [(top: 0.2, bottom: 0.24), (top: 0.3, bottom: 0.34)],
  left: 0.1,
  right: 0.9,
  ink: [
    (top: 0.05, bottom: 0.08),
    (top: 0.2, bottom: 0.28),
    (top: 0.3, bottom: 0.38),
  ],
  ratio: 0.7,
);

ExtractedLine _line(
  String text,
  double top, {
  int page = 1,
  double size = 10,
}) => ExtractedLine(
  text,
  page: page,
  size: size,
  top: top,
  bottom: top + 0.02,
  isMusic: _music.isMusic(top + 0.01),
);

void main() {
  test('sheet music is cut from the page, below its title', () {
    final song = splitLines(
      [
        _line('Santo', 0.05, size: 20),
        _line('San - to  San - to', 0.26),
        _line('il Si - gno - re', 0.36),
      ],
      fallbackTitle: 'Santo (Sol)',
      scores: {1: _music},
    ).single;
    expect(song.title, 'Santo');
    final part = song.score.single;
    expect(part.page, 1);
    expect(part.top, closeTo(0.2, 0.01));
    expect(part.bottom, closeTo(0.38, 0.01));
    expect(part.left, closeTo(0.1, 0.01));
    expect(song.hasChords, isFalse);
  });

  test('a page with nothing to read is still a song', () {
    final song = splitLines(
      const [],
      fallbackTitle: 'Gloria (Spartito)',
      scores: {1: _music},
    ).single;
    expect(song.title, 'Gloria');
    expect(song.body, isEmpty);
    expect(song.score, hasLength(1));
  });

  test('a few notes do not take the place of words and chords', () {
    final song = splitLines(
      [
        _line('Santo', 0.05, size: 20),
        for (var i = 0; i < 6; i++)
          _line('[Do]Santo il Signore [Sol]Dio numero $i', 0.5 + i * 0.05),
      ],
      fallbackTitle: 'Santo',
      scores: {1: _music},
    ).single;
    expect(song.score, isEmpty);
    expect(song.hasChords, isTrue);
  });
}
