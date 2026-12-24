import 'package:library_repository/library_repository.dart';

/// Songs and songbooks to test with: only what matters to a test is given.
SongSummary songSummary({int id = 1, String title = 'Ponte', String? number}) =>
    SongSummary(id: id, title: title, number: number);

Songbook songbook({int id = 1, String title = 'Canti', int songCount = 2}) =>
    Songbook(id: id, title: title, kind: SourceKind.text, songCount: songCount);

Song song({
  int id = 1,
  String body = '[G]Santo',
  int transpose = 0,
  int capo = 0,
  bool favorite = false,
}) => Song(
  id: id,
  title: 'Santo',
  body: body,
  transpose: transpose,
  capo: capo,
  favorite: favorite,
);
