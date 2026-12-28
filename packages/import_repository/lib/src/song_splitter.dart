/// Splits the text of a songbook into songs.
/// Pure Dart: runs in a background isolate.
library;

import 'dart:math' as math;

import 'package:import_repository/src/models/models.dart';
import 'package:import_repository/src/song_body.dart';
import 'package:import_repository/src/song_categories.dart';
import 'package:import_repository/src/song_score.dart';
import 'package:import_repository/src/song_titles.dart';
import 'package:song_format/song_format.dart';
import 'package:songbook_reader/songbook_reader.dart';

/// Entry point for plain text and ChordPro files.
List<SongDraft> splitText(String text, {required String fallbackTitle}) {
  if (RegExp(r'\{\s*(title|t)\s*:', caseSensitive: false).hasMatch(text)) {
    return _splitChordPro(text, fallbackTitle);
  }
  var page = 1;
  final lines = <ExtractedLine>[];
  for (final raw in text.replaceAll('\r\n', '\n').split('\n')) {
    final parts = raw.split('\f');
    for (var i = 0; i < parts.length; i++) {
      if (i > 0) page++;
      lines.add(ExtractedLine(parts[i], page: page));
    }
  }
  return splitLines(lines, fallbackTitle: fallbackTitle);
}

List<SongDraft> _splitChordPro(String text, String fallbackTitle) {
  final songs = text.split(
    RegExp(
      r'^\s*\{\s*(new_song|ns)\s*\}\s*$',
      multiLine: true,
      caseSensitive: false,
    ),
  );
  return [
    for (final s in songs)
      if (s.trim().isNotEmpty) _fromChordPro(s.trim(), fallbackTitle),
  ];
}

SongDraft _fromChordPro(String chordPro, String fallbackTitle) {
  final doc = SongDocument.parse(chordPro);
  final body = chordPro
      .split('\n')
      .where(
        (l) => !RegExp(
          r'^\s*\{\s*(title|t|artist|subtitle|st)\s*:',
          caseSensitive: false,
        ).hasMatch(l),
      )
      .join('\n')
      .trim();
  return SongDraft(
    title: doc.title ?? fallbackTitle,
    artist: doc.artist,
    body: body,
    pageStart: 1,
    pageEnd: 1,
    songKey: doc.key ?? _keyOf(doc),
  );
}

/// Entry point for extracted pages (PDF text, OCR). The pages with sheet music
/// are in [scores].
List<SongDraft> splitLines(
  List<ExtractedLine> input, {
  required String fallbackTitle,
  Map<int, PageLook> scores = const {},
}) {
  final lines = removeNoise([for (final l in input) l.wellWritten]);
  if (lines.every((l) => l.isBlank) && scores.isEmpty) return const [];

  final pages = {...scores.keys, for (final l in lines) l.page};
  final titles = <SongTitle>[];
  for (final title in findTitles(
    lines,
    fileName: fallbackTitle,
    isScore: scores.length * 2 >= pages.length,
  )) {
    if (titles.isNotEmpty && goesOn(title, titles.last)) {
      for (var i = title.start; i < title.end; i++) {
        lines[i] = ExtractedLine('', page: lines[i].page);
      }
    } else {
      titles.add(title);
    }
  }
  final book = wordsOf(lines);
  final categories = BookCategories.of(input);
  return [
    for (final (i, title) in titles.indexed)
      ?_buildSong(
        title,
        lines,
        next: titles.elementAtOrNull(i + 1),
        firstPage: pages.reduce(math.min),
        words: book,
        scores: scores,
        categories: categories,
      ),
  ];
}

SongDraft? _buildSong(
  SongTitle title,
  List<ExtractedLine> lines, {
  required SongTitle? next,
  required int firstPage,
  required Set<String> words,
  required Map<int, PageLook> scores,
  required BookCategories categories,
}) {
  final content = lines.sublist(title.end, next?.start ?? lines.length);
  final isWritten = title.end > title.start;
  final page = isWritten ? lines[title.start].page : firstPage;
  final (:artist, :key, body: written) = songBody(content, words: words);
  final score = scoreOf(
    content,
    scores,
    from: (page: page, y: isWritten ? lines[title.end - 1].bottom : 0),
    to: next == null
        ? null
        : (page: lines[next.start].page, y: lines[next.start].top),
  );
  final body = score.isEmpty ? written : wordsOfScore(written);
  if (body.isEmpty && score.isEmpty) return null;
  final last = content.where((l) => !l.isBlank).lastOrNull?.page ?? page;
  return SongDraft(
    title: title.text,
    artist: title.artist ?? artist,
    number: title.number,
    body: body,
    pageStart: page,
    pageEnd: score.isEmpty ? last : math.max(last, score.last.page),
    songKey: key ?? _keyOf(SongDocument.parse(body)),
    score: score,
    categories: categories.categoriesOf(
      title: title.text,
      number: title.number,
      page: page,
      opening: lines
          .getRange(title.start, math.min(title.end + 4, lines.length))
          .map((line) => line.text),
    ),
  );
}

String? _keyOf(SongDocument doc) {
  final key = estimateKey(doc.chords.toList());
  if (key == null) return null;
  final name = Chord.noteName(
    key.root,
    Notation.english,
    preferFlats: Chord.preferFlatsFor(key.root, minor: key.minor),
  );
  return key.minor ? '${name}m' : name;
}
