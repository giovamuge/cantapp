import 'dart:math' as math;

import 'package:app_ui/src/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:material_ui/material_ui.dart';

/// Something is going on: a ring that fills when it is known how much is left,
/// the system's own wheel when it is not.
class Progress extends StatelessWidget {
  const new({super.key, this.value, this.radius = 12, this.width = 3});

  /// 0 to 1.
  final double? value;
  final double radius;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final value = this.value;
    if (value == null) {
      return RepaintBoundary(
        child: CupertinoActivityIndicator(radius: radius, color: c.secondary),
      );
    }
    return Semantics(
      value: '${(value * 100).round()}%',
      child: CustomPaint(
        size: Size.fromRadius(radius),
        painter: _Ring(value, width, c.hairline, AppColors.brand),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  const new(this.value, this.width, this.track, this.color);
  final double value;
  final double width;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = track;
    canvas.drawOval(rect, paint);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        value.clamp(0, 1) * math.pi * 2,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.value != value || old.color != color || old.track != track;
}
