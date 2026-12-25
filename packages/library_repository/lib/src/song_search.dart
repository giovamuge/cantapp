import 'package:library_repository/src/models/search_match.dart';

/// A run of letters and digits, as the full-text index splits them.
final _word = RegExp(r'[\p{L}\p{N}\p{M}]+', unicode: true);
final _marks = RegExp(r'\p{M}', unicode: true);

const _accented = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿ';
const _plain = 'aaaaaaceeeeiiiinooooouuuuyy';

/// [text] as the index keeps it: small letters, no accents.
String fold(String text) {
  final folded = StringBuffer();
  for (final char in text.toLowerCase().replaceAll(_marks, '').split('')) {
    final i = _accented.indexOf(char);
    folded.write(i < 0 ? char : _plain[i]);
  }
  return folded.toString();
}

/// The words of a title, folded, one space between.
String titleWords(String title) =>
    [for (final match in _word.allMatches(title)) fold(match.group(0)!)]
        .join(' ');

/// The different words of a search, as typed but folded.
List<String> searchWords(String query) =>
    {for (final match in _word.allMatches(query)) fold(match.group(0)!)}
        .where((word) => word.isNotEmpty)
        .take(12)
        .toList();

/// A word that is searched and what stands for it in the library.
class SearchWord {
  /// Found as it was typed, at least as the start of longer words.
  const new typed(this.text) : terms = null;

  /// Not in the library: [terms] are the closest words that are.
  const new mistyped(this.text, List<String> this.terms);

  final String text;
  final List<String>? terms;

  /// Null when nothing in the library is like it.
  String? get fts => switch (terms) {
    null => '"$text"*',
    [] => null,
    final terms => '(${terms.map((term) => '"$term"').join(' OR ')})',
  };

  bool matches(String folded) =>
      terms?.contains(folded) ?? folded.startsWith(text);
}

/// How many slips are forgiven in a word: none in short ones, where another
/// letter makes another word.
int _slips(String word) => word.length < 4
    ? 0
    : word.length < 8
    ? 1
    : 2;

/// The words of [vocabulary], the most used first, closest to [word].
List<String> closestTerms(String word, Iterable<String> vocabulary) {
  // Numbers that look alike have nothing in common.
  if (word.contains(RegExp('[0-9]'))) return const [];
  var best = _slips(word);
  if (best == 0) return const [];
  var closest = <String>[];
  for (final term in vocabulary) {
    if (term.length < word.length - best) continue;
    final distance = _distance(word, term);
    if (distance < best) closest = [];
    if (distance <= best) {
      best = distance;
      closest.add(term);
    }
  }
  return closest.take(8).toList();
}

/// Letters to change, add, drop or swap to turn [word] into [term] or into
/// the start of it: the end may be still to type.
int _distance(String word, String term) {
  var beforeLast = List.filled(term.length + 1, 0);
  var last = List.generate(term.length + 1, (j) => j);
  for (var i = 1; i <= word.length; i++) {
    final row = List.filled(term.length + 1, i);
    for (var j = 1; j <= term.length; j++) {
      final same = word[i - 1] == term[j - 1];
      var cost = last[j - 1] + (same ? 0 : 1);
      if (last[j] + 1 < cost) cost = last[j] + 1;
      if (row[j - 1] + 1 < cost) cost = row[j - 1] + 1;
      if (i > 1 &&
          j > 1 &&
          word[i - 1] == term[j - 2] &&
          word[i - 2] == term[j - 1] &&
          beforeLast[j - 2] + 1 < cost) {
        cost = beforeLast[j - 2] + 1;
      }
      row[j] = cost;
    }
    beforeLast = last;
    last = row;
  }
  return last.reduce((a, b) => a < b ? a : b);
}

/// Where the words are in the title and, unless the title has them all, the
/// line of the lyrics that has the most.
SearchMatch findMatch(
  List<SearchWord> words, {
  required String title,
  required String lyrics,
}) {
  final (titleMarks, inTitle) = _marksIn(title, words);
  if (inTitle.length == words.length) return SearchMatch(title: titleMarks);
  String? best;
  var bestMarks = const <TextMark>[];
  var bestCount = 0;
  for (final line in lyrics.split('\n')) {
    final text = line.trim();
    final (marks, found) = _marksIn(text, words);
    if (found.length > bestCount && fold(text) != fold(title)) {
      best = text;
      bestMarks = marks;
      bestCount = found.length;
    }
  }
  return SearchMatch(title: titleMarks, line: best, lineMarks: bestMarks);
}

(List<TextMark>, Set<SearchWord>) _marksIn(
  String text,
  List<SearchWord> words,
) {
  final marks = <TextMark>[];
  final found = <SearchWord>{};
  for (final match in _word.allMatches(text)) {
    final folded = fold(match.group(0)!);
    final matching = words.where((word) => word.matches(folded));
    if (matching.isEmpty) continue;
    found.addAll(matching);
    marks.add((start: match.start, end: match.end));
  }
  return (marks, found);
}
