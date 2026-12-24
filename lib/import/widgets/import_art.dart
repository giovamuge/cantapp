import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Repeats an animation for as long as it is on screen; with reduced motion
/// it shows the single moment [still] instead.
///
/// Built once: who draws listens to the animation and only paints again.
class Looping extends StatefulWidget {
  const new({
    super.key,
    required this.duration,
    required this.still,
    required this.builder,
  });
  final Duration duration;
  final double still;
  final Widget Function(Animation<double> animation) builder;

  @override
  State<Looping> createState() => _LoopingState();
}

class _LoopingState extends State<Looping> with SingleTickerProviderStateMixin {
  late final _loop = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.value = widget.still;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_loop);
}

/// A sheet of paper with words and chords printed on it.
class PrintedSheet extends StatefulWidget {
  const new({super.key, required this.width, this.seed = 3});
  final double width;
  final int seed;

  static const aspectRatio = 0.71;

  @override
  State<PrintedSheet> createState() => _PrintedSheetState();
}

class _PrintedSheetState extends State<PrintedSheet> {
  // Always paper, also in the dark.
  late final ui.Image _image = printedLeaf(
    const Size(320, 320 / PrintedSheet.aspectRatio),
    AppColors.light,
    dark: false,
    seed: widget.seed,
    bound: false,
  );

  @override
  void dispose() {
    _image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    height: widget.width / PrintedSheet.aspectRatio,
    child: PaperShadow(
      child: RawImage(image: _image, fit: BoxFit.fill),
    ),
  );
}

class PaperShadow extends StatelessWidget {
  const new({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Color(0xFFFDFBF7),
      borderRadius: BorderRadius.all(Radius.circular(6)),
      boxShadow: [
        BoxShadow(
          color: Color(0x2E000000),
          blurRadius: 18,
          offset: Offset(0, 7),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(6)),
      child: child,
    ),
  );
}

/// Paints child [i] of a [Flow] centred on [center], turned and scaled around
/// its own centre.
void _paintAt(
  FlowPaintingContext context,
  int i,
  Offset center, {
  double angle = 0,
  double scale = 1,
  double opacity = 1,
}) {
  if (opacity <= 0) return;
  final size = context.getChildSize(i)!;
  context.paintChild(
    i,
    transform: Matrix4.translationValues(center.dx, center.dy, 0)
      ..rotateZ(angle)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-size.width / 2, -size.height / 2, 0, 1),
    opacity: opacity,
  );
}

/// Loose sheets that gather into a notebook.
class SheetsIntoNotebook extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 236,
      width: 330,
      child: Looping(
        duration: const Duration(milliseconds: 5400),
        still: 0.12,
        builder: (animation) => Flow(
          delegate: _GatheringSheets(animation),
          clipBehavior: Clip.none,
          children: [
            for (var i = 0; i < _GatheringSheets._starts.length; i++)
              PrintedSheet(width: 88, seed: 3 + i * 5),
            const NotebookThumb(songbookId: 1, width: 116),
          ],
        ),
      ),
    ),
  );
}

class _GatheringSheets extends FlowDelegate {
  new(this.animation) : super(repaint: animation);
  final Animation<double> animation;

  static const _starts = [
    (-104.0, -38.0, -0.34),
    (96.0, -58.0, 0.28),
    (-20.0, -96.0, 0.10),
  ];
  static const _appear = Interval(0, 0.14, curve: Curves.easeOut);
  static const _go = Interval(0.50, 0.92, curve: Curves.easeInOutCubic);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      constraints.loosen();

  @override
  void paintChildren(FlowPaintingContext context) {
    Offset standing(int i, double bottom) => Offset(
      context.size.width / 2,
      context.size.height - bottom - context.getChildSize(i)!.height / 2,
    );
    for (final (i, (x, y, angle)) in _starts.indexed) {
      // It appears, floats for a moment, then slips behind the cover.
      final p = (animation.value + i / _starts.length) % 1;
      final appear = _appear.transform(p);
      final go = _go.transform(p);
      final float = math.sin(p * math.pi * 4) * 4 * (1 - go);
      _paintAt(
        context,
        i,
        standing(i, 14) +
            Offset(
              x * (1 - go),
              y * (1 - go) + float - 26 * math.sin(go * math.pi),
            ),
        angle: angle * (1 - go),
        scale: 0.8 + 0.2 * appear,
        opacity: go >= 1 ? 0 : appear,
      );
    }
    _paintAt(context, _starts.length, standing(_starts.length, 8));
  }

  @override
  bool shouldRepaint(_GatheringSheets old) => old.animation != animation;
}

/// How scanning works: a tilted page, the frame that finds its edges, the
/// page straightened and put away, the next one.
class ScanningPages extends StatelessWidget {
  const new({super.key});

  static const _size = Size(300, 300);
  static const _sheet = Size(148, 148 / PrintedSheet.aspectRatio);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.fromSize(
      size: _size,
      child: Looping(
        duration: const Duration(milliseconds: 3600),
        still: 0.5,
        builder: (animation) => RepaintBoundary(
          child: CustomPaint(
            foregroundPainter: _FramePainter(animation),
            child: Flow(
              delegate: _ScannedPage(animation),
              clipBehavior: Clip.none,
              children: [
                PrintedSheet(width: _sheet.width, seed: 8),
                SizedBox.fromSize(
                  size: _sheet,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.brand,
                      borderRadius: BorderRadius.all(Radius.circular(6)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The moments of a scan, each from 0 to 1.
extension type _Scan(double t) {
  static const tilt = -0.13;

  double get enter =>
      const Interval(0, 0.16, curve: Curves.easeOutCubic).transform(t);
  double get find =>
      const Interval(0.16, 0.40, curve: Curves.easeInOutCubic).transform(t);
  double get flash =>
      math.sin(const Interval(0.46, 0.60).transform(t) * math.pi);
  double get straighten =>
      const Interval(0.54, 0.72, curve: Curves.easeInOutCubic).transform(t);
  double get leave =>
      const Interval(0.80, 1, curve: Curves.easeInCubic).transform(t);
}

/// The page, and the orange light over it.
class _ScannedPage extends FlowDelegate {
  new(this.animation) : super(repaint: animation);
  final Animation<double> animation;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      constraints.loosen();

  @override
  void paintChildren(FlowPaintingContext context) {
    final scan = _Scan(animation.value);
    final seen = scan.enter * (1 - scan.leave);
    final light = 0.12 * scan.find * (1 - scan.straighten) + 0.35 * scan.flash;
    for (final (i, opacity) in [(0, seen), (1, seen * light)]) {
      _paintAt(
        context,
        i,
        context.size.center(Offset(0, 60 * (1 - scan.enter) - 40 * scan.leave)),
        angle: _Scan.tilt * (1 - scan.straighten),
        scale: 1 + 0.04 * scan.straighten - 0.25 * scan.leave,
        opacity: opacity,
      );
    }
  }

  @override
  bool shouldRepaint(_ScannedPage old) => old.animation != animation;
}

/// Four corners that close in from the whole view to the page.
class _FramePainter extends CustomPainter {
  new(this.animation) : super(repaint: animation);
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final scan = _Scan(animation.value);
    final opacity = scan.enter * (1 - scan.straighten);
    if (opacity == 0) return;
    const sheet = ScanningPages._sheet;
    final frame = Size.lerp(
      Size(size.width - 24, size.height - 8),
      Size(sheet.width + 14, sheet.height + 14),
      scan.find,
    )!;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..rotate(_Scan.tilt * scan.find);
    final paint = Paint()
      ..color = AppColors.brand.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (final (sx, sy) in const [
      (-1.0, -1.0),
      (1.0, -1.0),
      (1.0, 1.0),
      (-1.0, 1.0),
    ]) {
      final corner = Offset(sx * frame.width / 2, sy * frame.height / 2);
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx - sx * 26, corner.dy)
          ..lineTo(corner.dx - sx * 8, corner.dy)
          ..quadraticBezierTo(
            corner.dx,
            corner.dy,
            corner.dx,
            corner.dy - sy * 8,
          )
          ..lineTo(corner.dx, corner.dy - sy * 26),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.animation != animation;
}

/// A band of light that goes down and up a page being read.
class ReadingLight extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Looping(
      duration: const Duration(milliseconds: 2600),
      still: 0.25,
      builder: (animation) => RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _LightPainter(animation),
        ),
      ),
    ),
  );
}

class _LightPainter extends CustomPainter {
  new(this.animation) : super(repaint: animation);
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final down = t < 0.5;
    final y =
        Curves.easeInOutSine.transform(down ? t * 2 : 2 - t * 2) * size.height;
    // The trail stays behind the line.
    final trail = down
        ? Rect.fromLTRB(0, y - 64, size.width, y)
        : Rect.fromLTRB(0, y, size.width, y + 64);
    final clear = AppColors.brand.withValues(alpha: 0);
    final glow = AppColors.brand.withValues(alpha: 0.30);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(
        trail,
        Paint()
          ..shader = ui.Gradient.linear(
            trail.topCenter,
            trail.bottomCenter,
            down ? [clear, glow] : [glow, clear],
          ),
      )
      ..drawRect(
        Rect.fromLTWH(0, y - 1.25, size.width, 2.5),
        Paint()..color = AppColors.brand,
      );
  }

  @override
  bool shouldRepaint(_LightPainter old) => old.animation != animation;
}
