import 'package:app_ui/src/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The thin line between two rows. Lists have one for each: it is only paint.
class Hairline extends StatelessWidget {
  const new({super.key, this.indent = 0, this.endIndent});

  /// Kept free on the left, and on the right without an [endIndent].
  final double indent;
  final double? endIndent;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 1),
    painter: _HairlinePainter(
      context.colors.hairline,
      indent,
      endIndent ?? indent,
    ),
  );
}

class _HairlinePainter extends CustomPainter {
  const new(this.color, this.indent, this.endIndent);
  final Color color;
  final double indent;
  final double endIndent;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTRB(indent, 0.25, size.width - endIndent, 0.75),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_HairlinePainter old) =>
      old.color != color || old.indent != indent || old.endIndent != endIndent;
}
