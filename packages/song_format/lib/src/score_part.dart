import 'package:meta/meta.dart';

/// A piece of a page of the original, where a song is written as sheet music.
/// Its edges are parts of the page, from 0 to 1.
@immutable
class ScorePart {
  const new({
    required this.page,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.ratio,
  });

  /// Reads what [toJson] wrote; null when it is something else.
  static ScorePart? fromJson(Object? json) => switch (json) {
    [
      final int page,
      final num left,
      final num top,
      final num right,
      final num bottom,
      final num ratio,
    ]
        when right > left && bottom > top && ratio > 0 =>
      ScorePart(
        page: page,
        left: left.toDouble(),
        top: top.toDouble(),
        right: right.toDouble(),
        bottom: bottom.toDouble(),
        ratio: ratio.toDouble(),
      ),
    _ => null,
  };

  /// 1-based page number.
  final int page;
  final double left;
  final double top;
  final double right;
  final double bottom;

  /// Width of the piece over its height, known before it is drawn.
  final double ratio;

  List<num> toJson() => [page, left, top, right, bottom, ratio];

  @override
  bool operator ==(Object other) =>
      other is ScorePart &&
      other.page == page &&
      other.left == left &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom &&
      other.ratio == ratio;

  @override
  int get hashCode => Object.hash(page, left, top, right, bottom, ratio);
}
