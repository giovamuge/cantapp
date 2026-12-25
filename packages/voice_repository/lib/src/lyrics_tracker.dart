import 'dart:math' as math;

/// Finds the words that are heard among those of the song.
///
/// Sung words are often heard wrong, so it is the last few words together that
/// say where the singer is, each of them allowed to be a little off. What is
/// near is believed easily; to go back, or far ahead, as when the chorus comes
/// again, it takes more words.
class LyricsTracker {
  new(List<String> lines, {int start = 0}) {
    for (final (i, line) in lines.indexed) {
      for (final word in wordsOf(line)) {
        _words.add(word);
        _lineOf.add(i);
      }
    }
    _lineCount = lines.length;
    jumpTo(start);
  }

  final _words = <String>[];
  final _lineOf = <int>[];
  late final int _lineCount;
  int _line = 0;

  /// The last word that was heard, -1 before the first.
  int _at = -1;

  int get line => _line;

  /// The singer is on [line], at its start.
  void jumpTo(int line) {
    _line = line.clamp(0, math.max(0, _lineCount - 1));
    final first = _lineOf.indexWhere((l) => l >= _line);
    _at = (first < 0 ? _words.length : first) - 1;
  }

  /// How many of the last words are looked at.
  static const _memory = 8;

  /// Takes everything heard since the last pause, and says whether it was
  /// found in the song.
  bool hear(String transcript) {
    final all = wordsOf(transcript);
    if (all.isEmpty || _words.isEmpty) return false;
    final heard = all.length > _memory
        ? all.sublist(all.length - _memory)
        : all;

    var best = -1;
    var bestScore = 0.0;
    // Local alignment: a word misheard, missed or added costs a little.
    var row = List<double>.filled(_words.length + 1, 0);
    for (var i = 0; i < heard.length; i++) {
      final next = List<double>.filled(_words.length + 1, 0);
      for (var j = 0; j < _words.length; j++) {
        final same = _likeness(heard[i], _words[j]);
        final score = [
          0.0,
          row[j] + (same > 0 ? same * _weight(_words[j]) : -_slip),
          row[j + 1] - _slip,
          next[j] - _slip,
        ].reduce(math.max);
        next[j + 1] = score;
        // Only what ends with the newest words says where the singer is now.
        if (i < heard.length - 2 || same == 0 || score < _needed(j)) continue;
        // Of two choruses alike, the nearest, and rather the one to come.
        final far = math.min((j - _at).abs(), 20);
        final net = score - (j < _at ? 0.06 : 0.03) * far;
        if (net > bestScore) {
          bestScore = net;
          best = j;
        }
      }
      row = next;
    }
    if (best < 0) return false;
    // The same words told again, one of them corrected.
    if (best < _at && _at - best < heard.length) return true;
    _at = best;
    // With its last word a line is over: the eyes are already on the next.
    final ended =
        best + 1 == _words.length || _lineOf[best + 1] > _lineOf[best];
    _line = ended && best + 1 < _words.length
        ? _lineOf[best + 1]
        : _lineOf[best];
    return true;
  }

  static const _slip = 0.4;

  /// How sure it must be to move to word [j].
  double _needed(int j) => switch (_lineOf[j] - _line) {
    0 || 1 => 0.9,
    2 || -1 || -2 => 1.7,
    > 2 => 2.5,
    _ => 2.8,
  };

  /// "e", "di", "che" are everywhere.
  static double _weight(String word) => word.length <= 3 ? 0.5 : 1;

  /// 1 for the same word, less for one a little different, 0 for another.
  static double _likeness(String a, String b) {
    if (a == b) return 1;
    final shorter = math.min(a.length, b.length);
    if (shorter < 4) return 0;
    final allowed = shorter >= 7 ? 2 : 1;
    if ((a.length - b.length).abs() > allowed) return 0;
    return _distance(a, b) <= allowed ? 0.8 : 0;
  }

  static int _distance(String a, String b) {
    var row = [for (var j = 0; j <= b.length; j++) j];
    for (var i = 0; i < a.length; i++) {
      final next = [i + 1];
      for (var j = 0; j < b.length; j++) {
        next.add(
          [
            row[j] + (a.codeUnitAt(i) == b.codeUnitAt(j) ? 0 : 1),
            row[j + 1] + 1,
            next[j] + 1,
          ].reduce(math.min),
        );
      }
      row = next;
    }
    return row.last;
  }

  /// Lower case, without accents and single letters.
  static List<String> wordsOf(String text) => [
    for (final m in _word.allMatches(_plain(text.toLowerCase())))
      if (m[0]!.length > 1) m[0]!,
  ];

  static final _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

  static String _plain(String text) =>
      text.replaceAllMapped(RegExp('[à-ÿ]'), (m) => _bare[m[0]] ?? m[0]!);

  static final Map<String, String> _bare = {
    for (final MapEntry(:key, :value) in const {
      'a': 'àáâãäå',
      'c': 'ç',
      'e': 'èéêë',
      'i': 'ìíîï',
      'n': 'ñ',
      'o': 'òóôõö',
      'u': 'ùúûü',
    }.entries)
      for (final letter in value.split('')) letter: key,
  };
}
