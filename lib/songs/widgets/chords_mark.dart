import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Says that a song can be played. Not in which key: that depends on how it
/// is transposed and is told by the song itself.
class ChordsMark extends StatelessWidget {
  const new({super.key, this.size = 17, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.songHasChords,
    child: CustomPaint(
      size: Size.square(size),
      painter: _GuitarPainter(color ?? context.colors.accent),
    ),
  );
}

class _GuitarPainter extends CustomPainter {
  const new(this.color);
  final Color color;

  /// Cut out once for all the rows that have it.
  static final Path _body = Path.combine(
    PathOperation.difference,
    Path.combine(
      PathOperation.union,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 20), radius: 6.6)),
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 13), radius: 4.9)),
    ),
    Path()..addOval(Rect.fromCircle(center: const Offset(12, 16), radius: 2.1)),
  );

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn upright on a 24 x 24 grid, then leaned to the right.
    canvas
      ..scale(size.width / 24)
      ..translate(12, 12)
      ..rotate(math.pi / 4)
      ..translate(-12, -12);
    final fill = Paint()..color = color;
    canvas
      ..drawPath(_body, fill)
      ..drawRect(const Rect.fromLTWH(10.9, -2, 2.2, 12), fill)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(9.7, -5.4, 4.6, 4.6),
          const Radius.circular(1.2),
        ),
        fill,
      );
  }

  @override
  bool shouldRepaint(_GuitarPainter old) => old.color != color;
}
