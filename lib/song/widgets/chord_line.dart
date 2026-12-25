// A render object is told what to paint and never asked.
// ignore_for_file: avoid_setters_without_getters

import 'dart:math' as math;

import 'package:cantapp/song/widgets/sheet_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

/// Look of a chord label: its background and the room around the text.
@immutable
class ChordTagStyle {
  const new({
    required this.color,
    required this.padding,
    required this.radius,
    required this.gap,
  });

  final Color color;
  final EdgeInsets padding;
  final double radius;

  /// Space between a label and the words under it, and between two labels.
  final double gap;

  @override
  bool operator ==(Object other) =>
      other is ChordTagStyle &&
      other.color == color &&
      other.padding == padding &&
      other.radius == radius &&
      other.gap == gap;

  @override
  int get hashCode => Object.hash(color, padding, radius, gap);
}

/// A lyric line with each chord above the word it falls on, wrapping at word
/// boundaries. One render object per line: no widget, element or paragraph
/// render object per word, and nothing is redone unless the words, the chord
/// display or the styles change.
class ChordLyricLine extends LeafRenderObjectWidget {
  const new({
    super.key,
    required this.cells,
    required this.display,
    required this.chordStyle,
    required this.lyricStyle,
    required this.tagStyle,
    this.onChordTap,
  });

  final List<WordCell> cells;
  final ChordDisplay display;
  final TextStyle chordStyle;
  final TextStyle lyricStyle;
  final ChordTagStyle tagStyle;

  /// Called with the chord as written in the song, before transposition.
  final ValueChanged<Chord>? onChordTap;

  @override
  RenderChordLyricLine createRenderObject(BuildContext context) =>
      RenderChordLyricLine(
        cells: cells,
        display: display,
        chordStyle: chordStyle,
        lyricStyle: lyricStyle,
        tagStyle: tagStyle,
        onChordTap: onChordTap,
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderChordLyricLine renderObject,
  ) {
    renderObject
      ..cells = cells
      ..display = display
      ..chordStyle = chordStyle
      ..lyricStyle = lyricStyle
      ..tagStyle = tagStyle
      ..onChordTap = onChordTap
      ..textScaler = MediaQuery.textScalerOf(context)
      ..textDirection = Directionality.of(context);
  }
}

class RenderChordLyricLine extends RenderBox
    with RelayoutWhenSystemFontsChangeMixin {
  new({
    required this._cells,
    required this._display,
    required this._chordStyle,
    required this._lyricStyle,
    required this._tagStyle,
    required this._textScaler,
    required this._textDirection,
    this.onChordTap,
  });

  List<WordCell> _cells;
  set cells(List<WordCell> value) {
    if (identical(value, _cells)) return;
    _cells = value;
    _invalidate();
  }

  ChordDisplay _display;
  set display(ChordDisplay value) {
    if (value == _display) return;
    _display = value;
    _invalidate();
  }

  TextStyle _chordStyle;
  set chordStyle(TextStyle value) {
    if (value == _chordStyle) return;
    _chordStyle = value;
    _invalidate();
  }

  TextStyle _lyricStyle;
  set lyricStyle(TextStyle value) {
    if (value == _lyricStyle) return;
    _lyricStyle = value;
    _invalidate();
  }

  ChordTagStyle _tagStyle;
  set tagStyle(ChordTagStyle value) {
    if (value == _tagStyle) return;
    _tagStyle = value;
    _invalidate();
  }

  ValueChanged<Chord>? onChordTap;
  late final _tap = TapGestureRecognizer(debugOwner: this)..onTapUp = _onTapUp;

  TextScaler _textScaler;
  set textScaler(TextScaler value) {
    if (value == _textScaler) return;
    _textScaler = value;
    _invalidate();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    _invalidate();
  }

  // Measured text, built lazily and reused across layouts and paints.
  List<TextPainter?> _chords = const [];
  List<TextPainter> _words = const [];
  double _chordHeight = 0;
  double _lyricHeight = 0;
  bool _measured = false;
  List<Offset> _offsets = const [];

  void _invalidate() {
    _measured = false;
    markNeedsLayout();
    markNeedsSemanticsUpdate();
  }

  @override
  void systemFontsDidChange() {
    super.systemFontsDidChange();
    _measured = false;
  }

  TextPainter _painter(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: _textDirection,
    textScaler: _textScaler,
    maxLines: 1,
  )..layout();

  void _measure() {
    if (_measured) return;
    _disposePainters();
    _chords = [
      for (final c in _cells)
        if (c.chord case final chord?)
          _painter(_display.format(chord), _chordStyle)
        else
          null,
    ];
    _words = [for (final c in _cells) _painter(c.word, _lyricStyle)];
    final chordProbe = _painter('\u00A0', _chordStyle);
    final lyricProbe = _painter('\u00A0', _lyricStyle);
    _chordHeight =
        chordProbe.height + _tagStyle.padding.vertical + _tagStyle.gap;
    _lyricHeight = lyricProbe.height;
    chordProbe.dispose();
    lyricProbe.dispose();
    _measured = true;
  }

  /// Width of the label above a cell and the gap after it; 0 without chord.
  double _labelWidth(int i) {
    final label = _chords[i];
    return label == null
        ? 0
        : label.width + _tagStyle.padding.horizontal + _tagStyle.gap;
  }

  double _cellWidth(int i) => math.max(_labelWidth(i), _words[i].width);

  /// Places the cells left to right, starting a row when the next one would
  /// overflow. A label may hang over the words after its own; only the next
  /// label is pushed away, so chords do not tear the lyrics apart. A row
  /// without labels has no room for them either.
  ///
  /// Returns the size and, when [offsets] is given, fills it.
  Size _place(double maxWidth, [List<Offset>? offsets]) {
    _measure();
    if (_cells.isEmpty) return Size.zero;
    final placed = offsets ?? <Offset>[];
    var rowStart = 0;
    var labelled = false;
    // Where the next row starts, once it is known what this one has.
    double closeRow(double y) {
      if (labelled) return y + _chordHeight + _lyricHeight;
      for (var i = rowStart; i < placed.length; i++) {
        placed[i] = placed[i].translate(0, -_chordHeight);
      }
      return y + _lyricHeight;
    }

    var x = 0.0;
    var y = 0.0;
    var widest = 0.0;
    var labelEnd = 0.0;
    for (var i = 0; i < _cells.length; i++) {
      final label = _labelWidth(i);
      if (label > 0 && x < labelEnd) x = labelEnd;
      if (x > 0 && x + _cellWidth(i) > maxWidth) {
        x = labelEnd = 0;
        y = closeRow(y);
        rowStart = i;
        labelled = false;
      }
      placed.add(Offset(x, y));
      if (label > 0) {
        labelEnd = x + label;
        labelled = true;
      }
      x += _words[i].width;
      widest = math.max(widest, math.max(x, labelEnd));
    }
    return Size(widest, closeRow(y));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final placed = _place(constraints.maxWidth);
    return constraints.constrain(
      Size(
        constraints.hasBoundedWidth ? constraints.maxWidth : placed.width,
        placed.height,
      ),
    );
  }

  @override
  void performLayout() {
    final offsets = <Offset>[];
    final placed = _place(constraints.maxWidth, offsets);
    _offsets = offsets;
    size = constraints.constrain(
      Size(
        constraints.hasBoundedWidth ? constraints.maxWidth : placed.width,
        placed.height,
      ),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    _measure();
    var widest = 0.0;
    for (var i = 0; i < _cells.length; i++) {
      final w = _cellWidth(i);
      if (w > widest) widest = w;
    }
    return widest;
  }

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _place(double.infinity).width;

  @override
  double computeMinIntrinsicHeight(double width) => _place(width).height;

  @override
  double computeMaxIntrinsicHeight(double width) => _place(width).height;

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final lyricShift = Offset(0, _chordHeight);
    final fill = Paint()..color = _tagStyle.color;
    final radius = Radius.circular(_tagStyle.radius);
    for (var i = 0; i < _offsets.length; i++) {
      final at = offset + _offsets[i];
      final chord = _chords[i];
      if (chord != null) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(_tagRect(i).shift(offset), radius),
          fill,
        );
        chord.paint(canvas, at + _tagStyle.padding.topLeft);
      }
      _words[i].paint(canvas, at + lyricShift);
    }
  }

  Rect _tagRect(int i) =>
      _offsets[i] & _tagStyle.padding.inflateSize(_chords[i]!.size);

  /// The chord under a finger: labels are small, so they catch a bit around.
  Chord? _chordAt(Offset position) {
    for (var i = 0; i < _offsets.length; i++) {
      if (_chords[i] == null || !_tagRect(i).inflate(8).contains(position)) {
        continue;
      }
      return _cells[i].chord!.parsedChord;
    }
    return null;
  }

  // Touches outside the labels fall through to the sheet.
  @override
  bool hitTestSelf(Offset position) =>
      onChordTap != null && _chordAt(position) != null;

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent) _tap.addPointer(event);
  }

  void _onTapUp(TapUpDetails details) {
    final chord = _chordAt(globalToLocal(details.globalPosition));
    if (chord != null) onChordTap?.call(chord);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    // Screen readers get the lyrics as a sentence, not word by word.
    config
      ..isSemanticBoundary = true
      ..label = _cells
          .map((c) => c.word)
          .join()
          .replaceAll('\u00A0', ' ')
          .trim()
      ..textDirection = _textDirection;
  }

  void _disposePainters() {
    for (final p in _chords) {
      p?.dispose();
    }
    for (final p in _words) {
      p.dispose();
    }
    _chords = const [];
    _words = const [];
  }

  @override
  void dispose() {
    _tap.dispose();
    _disposePainters();
    super.dispose();
  }
}
