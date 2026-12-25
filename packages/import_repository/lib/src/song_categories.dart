/// Finds what the songs of a book are for: in its index, where they are under
/// headings such as "CANTI D'INGRESSO", on the pages that open its parts, or
/// beside a title.
library;

import 'package:import_repository/src/song_titles.dart';
import 'package:song_format/song_format.dart';
import 'package:songbook_reader/songbook_reader.dart';

/// The categories a book gives to its songs.
class BookCategories {
  const new _(this._entries, this._parts);

  /// Reads them from all the pages, before indexes are taken away.
  factory of(List<ExtractedLine> lines) {
    final pages = <int, List<ExtractedLine>>{};
    for (final line in lines) {
      if (!line.isBlank) (pages[line.page] ??= []).add(line);
    }
    final entries = <_Entry>[];
    final parts = <({int page, String name})>[];
    final body = bodySize(lines);
    String? name;
    var indexPage = -1;
    for (final MapEntry(key: page, value: written) in pages.entries) {
      if (isIndex(written)) {
        // An index goes on over the next page.
        if (page != indexPage + 1) name = null;
        indexPage = page;
        for (final line in written) {
          final text = line.text.trim();
          if (_entry.firstMatch(text) case final entry?) {
            if (name == null) continue;
            entries.add((
              number: entry.namedGroup('lead') ?? entry.namedGroup('trail'),
              words: _words(
                entry.namedGroup('title') ?? entry.namedGroup('named')!,
              ),
              name: name,
            ));
          } else if (_index.hasMatch(text)) {
            name = null;
          } else if (_isHeading(line, written)) {
            name = categoryName(text);
          }
        }
      } else if (page > pages.keys.first && isDivider(written, body)) {
        final title = written.map((line) => line.text.trim()).join(' ');
        parts.add((page: page, name: categoryName(title) ?? ''));
      }
    }
    // One heading over all the songs says nothing about any of them.
    final told = {for (final entry in entries) entry.name}.length > 1;
    // Neither does a part that goes on for most of the book: the pages that
    // open the others were not read.
    final ends = [
      ...parts.skip(1).map((part) => part.page),
      pages.keys.lastOrNull ?? 0,
    ];
    final whole = parts.indexed.every(
      (part) => ends[part.$1] - part.$2.page < pages.length * 0.4,
    );
    return BookCategories._(
      told ? entries : const [],
      whole ? parts : const [],
    );
  }

  final List<_Entry> _entries;
  final List<({int page, String name})> _parts;

  /// The categories of a song: what is written beside its [title] in the
  /// [opening] of it, the index, the part of the book it is in, what it is.
  List<String> categoriesOf({
    required String title,
    required int page,
    String? number,
    Iterable<String> opening = const [],
  }) {
    final words = _words(title);
    final found = {
      for (final text in opening)
        if (_beside.firstMatch(text)?.group(0) case final note?)
          ?categoryName(note),
      for (final entry in _entries)
        if (_matches(entry, words, number)) entry.name,
    };
    if (found.isEmpty) {
      final part = _parts.where((part) => part.page <= page).lastOrNull?.name;
      if (part != null && part.isNotEmpty) found.add(part);
    }
    if (_ordinary[words.join(' ')] case final name?) found.add(name);
    final keys = <String>{};
    return [
      for (final name in found)
        if (keys.add(_words(name).join(' '))) name,
    ];
  }

  static bool _matches(_Entry entry, List<String> words, String? number) {
    if (words.isEmpty || entry.words.isEmpty) return false;
    final common = words.toSet().intersection(entry.words.toSet()).length;
    // The number may be the one of a page: alone it is not enough.
    if (number != null && entry.number == number && common > 0) return true;
    final (short, long) = words.length < entry.words.length
        ? (words, entry.words)
        : (entry.words, words);
    if (short.length == long.length) return common == words.toSet().length;
    // Indexes cut long titles; short ones would be the start of many.
    return short.length >= 3 &&
        long.take(short.length).join(' ') == short.join(' ');
  }
}

typedef _Entry = ({String? number, List<String> words, String name});

final _entry = RegExp(
  r'^(?:[.(]?(?<lead>\d{1,4})\s*[.)\-–—:°]*\s*(?<title>\p{L}?\S.*)|'
  r'(?<named>\S.*?)[\s.…_]+(?<trail>\d{1,4}))$',
  unicode: true,
);
final _index = RegExp(
  r'^(indice|index|índice|sommario|table|inhalt|contents)\b',
  caseSensitive: false,
);
final _date = RegExp(r'\d');
final _letters = RegExp(r'\p{L}+', unicode: true);

/// "Canti di", "Canto d'": every heading would start with it.
final _songsFor = RegExp(
  r'^(?:canti|canto|cantos?|chants?|songs?|lieder)\s+'
  r"(?:(?:d|dell|all)\s*['’]\s*|(?:di|de|del|della|dello|dei|degli|delle|"
  r'per la|per il|per|para|pour|for|of|zu|zur|zum|a|al|alla)\s+)?',
  caseSensitive: false,
);

/// A note next to a title.
final _beside = RegExp(
  r"canto\s+(?:d\s*['’]\s*|di\s+)(?:ingresso|inizio|offertorio|comunione|"
  'congedo|ringraziamento|adorazione|lode)',
  caseSensitive: false,
);

/// The songs of every Mass are known by their title.
const _ordinary = {
  'alleluia': 'Alleluia',
  'santo': 'Santo',
  'santo santo santo': 'Santo',
  'sanctus': 'Santo',
  'gloria': 'Gloria',
  'gloria a dio': 'Gloria',
  'gloria a dio nell alto dei cieli': 'Gloria',
  'gloria nell alto dei cieli': 'Gloria',
  'agnello di dio': 'Agnello di Dio',
  'agnus dei': 'Agnello di Dio',
  'kyrie': 'Kyrie',
  'kyrie eleison': 'Kyrie',
  'signore pieta': 'Kyrie',
  'credo': 'Credo',
  'padre nostro': 'Padre nostro',
};

/// Written to be seen among the entries: larger, bolder or in capitals.
bool _isHeading(ExtractedLine line, List<ExtractedLine> page) {
  final text = line.text.trim();
  if (text.length > 40 || _date.hasMatch(text) || isChordLine(text)) {
    return false;
  }
  if (_letters.allMatches(text).fold(0, (n, m) => n + m.group(0)!.length) < 3) {
    return false; // "A", "B": an alphabet.
  }
  final entries = page.where((l) => _entry.hasMatch(l.text.trim()));
  if (entries.isEmpty) return false;
  bool most(bool Function(ExtractedLine) test) =>
      entries.where(test).length * 2 > entries.length;
  final upper = text == text.toUpperCase();
  return line.bold && !most((l) => l.bold) ||
      line.size > bodySize(page) * 1.08 ||
      upper && !most((l) => l.text == l.text.toUpperCase());
}

/// A heading as a name: "CANTI D'AVVENTO/NATALE" is "Avvento/Natale". Null when
/// nothing is left.
String? categoryName(String heading) {
  final name = tidyTitle(heading)
      .replaceFirst(_songsFor, '')
      .replaceAll(RegExp(r'\s*/\s*'), '/')
      .replaceAll(RegExp(r'^/+|/+$'), '');
  if (_words(name).isEmpty || name.length > 40) return null;
  if (_ordinary[_words(name).join(' ')] case final known?) return known;
  // Every part of it stands on its own.
  return name
      .split('/')
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join('/');
}

const _accents = {
  'à': 'a', 'á': 'a', 'è': 'e', 'é': 'e', 'ì': 'i', 'í': 'i', //
  'ò': 'o', 'ó': 'o', 'ù': 'u', 'ú': 'u',
};

List<String> _words(String text) {
  final plain = text
      .toLowerCase()
      .replaceAll(RegExp(r'\([^)]*\)?'), ' ')
      .replaceAllMapped(RegExp('[àáèéìíòóùú]'), (m) => _accents[m[0]]!);
  return [for (final m in _letters.allMatches(plain)) m.group(0)!];
}
