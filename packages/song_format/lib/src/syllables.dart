/// Where the syllables of a word start. Chords are sung on a syllable, and
/// printed only about above it. The rules are those shared by Italian, Spanish
/// and Latin; in other languages they are a fair guess.
library;

const _vowels = 'aeiouyàáâäèéêëìíîïòóôöùúûü';

/// Consonants that start a syllable together.
final _onset = RegExp(
  r'^(?:s?(?:[pbtdcgf][lr]?|[mnvq])|s?ch|s?gh|gn|gl|sc|v[lr]|qu|\p{L})$',
  unicode: true,
);

/// Where every syllable of [word] starts, the first at 0. Two vowels may be
/// sung apart, "mi-a": they are when the second is at [apart].
List<int> syllableStarts(String word, {int apart = -1}) {
  final text = word.toLowerCase();
  bool vowel(int i) => _vowels.contains(text[i]);
  final starts = <int>[0];
  var last = -1;
  for (var i = 0; i < text.length; i++) {
    if (!vowel(i)) continue;
    if (last >= 0) {
      if (i == last + 1) {
        if (i == apart) starts.add(i);
      } else {
        var from = last + 1;
        while (from < i - 1 && !_onset.hasMatch(text.substring(from, i))) {
          from++;
        }
        starts.add(from);
      }
    }
    last = i;
  }
  return starts;
}

/// The start of the syllable nearest to [letter] in [word]; [letter] itself
/// when none is near.
int nearestSyllable(String word, int letter) {
  if (letter <= 0 || letter >= word.length) return letter;
  var best = letter;
  var distance = 3;
  for (final start in syllableStarts(word, apart: letter)) {
    final d = (start - letter).abs();
    if (d < distance) {
      best = start;
      distance = d;
    }
  }
  return best;
}
