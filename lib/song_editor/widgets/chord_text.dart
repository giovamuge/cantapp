import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

/// The words of a song while they are written: chords and labels stand out.
class ChordTextController extends TextEditingController {
  /// Where the chords start that were proposed and nobody has checked yet.
  Set<int> get proposed => _proposed;
  Set<int> _proposed = const {};

  /// Fills in the chords that are missing, for the user to check.
  void propose() {
    final (:body, :proposed) = completeChords(text);
    _set(body, proposed);
  }

  /// What was proposed is right.
  void acceptProposed() => _set(text, const {});

  /// Takes away what was proposed; what the user has chosen stays.
  void discardProposed() {
    var body = text;
    for (final at in _proposed.toList()..sort((a, b) => b - a)) {
      // The space goes with a chord put after the last word.
      final from = at > 0 && body[at - 1] == ' ' && _endsLine(body, at)
          ? at - 1
          : at;
      body = body.replaceRange(from, body.indexOf(']', at) + 1, '');
    }
    _set(body, const {});
  }

  static bool _endsLine(String body, int chord) {
    final after = body.indexOf(']', chord) + 1;
    return after == body.length || body[after] == '\n';
  }

  /// Puts [chord] on [word], or takes away the one it has. What the user has
  /// touched is checked.
  void place(SourceWord word, String? chord) {
    final body = placeChord(text, word, chord);
    final moved = body.length - text.length;
    _set(body, {
      for (final at in _proposed)
        if (at < word.start) at else if (at > word.start) at + moved,
    });
  }

  void _set(String body, Set<int> proposed) {
    _proposed = proposed;
    if (body == text) {
      notifyListeners();
    } else {
      text = body;
    }
  }

  static final _marks = RegExp(r'\[[^\]\n]{1,16}\]|\{[^}\n]*\}');

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    required bool withComposing,
    TextStyle? style,
  }) {
    final c = context.colors;
    final spans = <TextSpan>[];
    var end = 0;
    for (final m in _marks.allMatches(text)) {
      spans
        ..add(TextSpan(text: text.substring(end, m.start)))
        ..add(
          TextSpan(
            text: m.group(0),
            style: TextStyle(
              color: text[m.start] == '[' ? c.accent : c.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      end = m.end;
    }
    spans.add(TextSpan(text: text.substring(end)));
    return TextSpan(style: style, children: spans);
  }
}

/// Puts the chords of a pasted text, written above the words, into the words.
class PastedChordsFormatter extends TextInputFormatter {
  /// More than anybody types at once.
  static const _pasted = 12;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.length - oldValue.text.length < _pasted) return newValue;
    final placed = placeWrittenChords(text);
    if (placed == text) return newValue;
    final after = text.length - math.max<int>(newValue.selection.end, 0);
    return TextEditingValue(
      text: placed,
      selection: TextSelection.collapsed(
        offset: math.max<int>(placed.length - after, 0),
      ),
    );
  }
}
