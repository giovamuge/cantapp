// Drawing reads better one shape at a time.
// ignore_for_file: cascade_invocations

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app_ui/src/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Cover material of a songbook.
class NotebookStyle {
  const new(this.cover, this.elastic);
  final Color cover;
  final Color elastic;

  static const all = [
    NotebookStyle(Color(0xFFED7505), Color(0xFFB24F00)),
    NotebookStyle(Color(0xFF261F1A), Color(0xFFED7505)),
    NotebookStyle(Color(0xFF73381A), Color(0xFF401C0A)),
    NotebookStyle(Color(0xFFD9BD96), Color(0xFF6B401F)),
  ];

  /// Each songbook keeps its color for life.
  static NotebookStyle of(int songbookId) => all[(songbookId - 1) % all.length];
}

/// What is drawn of a notebook: all of it, or a piece while it comes apart.
enum NotebookPart {
  whole,

  /// What lies under the front cover: the pages on the back cover.
  block,

  /// The front cover with its band, without the elastic.
  front,
}

/// A songbook as a leatherette notebook: spine fold, elastic, page edges,
/// ribbon and a paper band carrying the title. Drawn by code, sharp at any
/// size and the same on every platform.
class NotebookCover extends StatelessWidget {
  const new({
    super.key,
    required this.songbookId,
    required this.title,
    required this.songsLabel,
    this.part = NotebookPart.whole,
  });

  static const aspectRatio = 0.72;

  /// Room under the cover for the ribbon.
  static const ribbon = 11.0;

  final int songbookId;
  final String title;

  /// How many songs it has, in words.
  final String songsLabel;

  final NotebookPart part;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: CustomPaint(
        painter: _NotebookPainter(NotebookStyle.of(songbookId), part: part),
        child: part == NotebookPart.block
            ? null
            : LayoutBuilder(
                builder: (context, box) => _band(context, box.biggest),
              ),
      ),
    ),
  );

  Widget _band(BuildContext context, Size size) {
    final band = _NotebookPainter.bandOf(size);
    final u = size.width / 170;
    final width = size.width * (_NotebookPainter.elasticAt - 0.02) - 30 * u;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    return Stack(
      children: [
        Positioned(
          left: 30 * u,
          width: width,
          top: band.top,
          height: band.height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textScaler: scaler,
                style: _fit(context, width, u, scaler),
              ),
              SizedBox(height: 2 * u),
              Text(
                songsLabel,
                maxLines: 1,
                textScaler: scaler,
                style: TextStyle(
                  fontSize: 12 * u,
                  height: 1.2,
                  color: AppColors.ink.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The largest size at which the title takes two lines without breaking a
  /// word.
  TextStyle _fit(
    BuildContext context,
    double width,
    double u,
    TextScaler scaler,
  ) {
    final base = DefaultTextStyle.of(context).style;
    late TextStyle style;
    for (final size in const [18.0, 16.0, 14.0, 12.5]) {
      style = TextStyle(
        fontSize: size * u,
        height: 1.2,
        letterSpacing: -0.2,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      );
      final painter = TextPainter(
        text: TextSpan(text: title, style: base.merge(style)),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 2,
      )..layout(maxWidth: width);
      final fits =
          !painter.didExceedMaxLines && painter.minIntrinsicWidth <= width;
      painter.dispose();
      if (fits) break;
    }
    return style;
  }
}

/// The same notebook as a thumbnail, without words.
class NotebookThumb extends StatelessWidget {
  const new({super.key, required this.songbookId, this.width = 36});
  final int songbookId;
  final double width;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size(width, width / NotebookCover.aspectRatio),
      painter: _NotebookPainter(NotebookStyle.of(songbookId), plain: true),
    ),
  );
}

/// The inside of the cover: its border and the paper glued on it.
class NotebookLining extends StatelessWidget {
  const new({super.key, required this.songbookId});
  final int songbookId;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Color.lerp(NotebookStyle.of(songbookId).cover, Colors.black, 0.18),
      borderRadius: const BorderRadius.horizontal(
        left: Radius.circular(4),
        right: Radius.circular(13),
      ),
    ),
    child: const Padding(
      padding: EdgeInsets.fromLTRB(0, 5, 5, 5),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _NotebookPainter._paper,
          borderRadius: BorderRadius.horizontal(right: Radius.circular(9)),
        ),
      ),
    ),
  );
}

/// The elastic that keeps a notebook closed. Pulled by [pull], in widths of the
/// notebook, it bows out to the right.
void paintElastic(
  Canvas canvas,
  Size size,
  NotebookStyle style, {
  double pull = 0,
}) {
  final u = size.width / 170;
  final bottom = size.height - 4.5 * u;
  final left = size.width * _NotebookPainter.elasticAt;
  final width = 7.5 * u;
  // Its ends turn around the edges, and follow less than the middle.
  final ends = pull * size.width * 0.45;
  final middle = pull * size.width * 1.55;
  final path = Path()
    ..moveTo(left + ends, 0)
    ..quadraticBezierTo(left + middle, bottom / 2, left + ends, bottom)
    ..lineTo(left + ends + width, bottom)
    ..quadraticBezierTo(
      left + middle + width * (1 - pull),
      bottom / 2,
      left + ends + width,
      0,
    )
    ..close();
  canvas.drawPath(
    path.shift(Offset(u + pull * 8 * u, pull * 6 * u)),
    Paint()
      ..color = Colors.black.withValues(alpha: 0.35 - 0.6 * pull)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, (1.4 + pull * 8) * u),
  );
  canvas.drawPath(path, Paint()..color = style.elastic);
  canvas.drawPath(
    path,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(left + ends, 0),
        Offset(left + ends + width, 0),
        [
          Colors.white.withValues(alpha: 0.18),
          Colors.transparent,
          Colors.black.withValues(alpha: 0.22),
        ],
        const [0, 0.5, 1],
      ),
  );
}

class _NotebookPainter extends CustomPainter {
  new(this.style, {this.plain = false, this.part = NotebookPart.whole});
  final NotebookStyle style;
  final NotebookPart part;

  /// Cover, spine and elastic only: for thumbnails.
  final bool plain;

  static const _paper = Color(0xFFF7F0DE);
  static const elasticAt = 0.845;

  static Rect bandOf(Size s) =>
      Rect.fromLTWH(0, s.height * 0.54, s.width, s.height * 0.37);

  @override
  void paint(Canvas canvas, Size size) {
    if (part != NotebookPart.front) _paintBlock(canvas, size);
    if (part != NotebookPart.block) _paintFront(canvas, size);
    if (part == NotebookPart.whole) paintElastic(canvas, size, style);
  }

  static RRect _shape(double width, double height, double r) =>
      RRect.fromLTRBAndCorners(
        0,
        0,
        width,
        height,
        topLeft: Radius.circular(r * 0.3),
        bottomLeft: Radius.circular(r * 0.3),
        topRight: Radius.circular(r),
        bottomRight: Radius.circular(r),
      );

  /// Ribbon, shadow, back cover and pages.
  void _paintBlock(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final u = w / 170;
    Color shade(Color c, double by) => Color.lerp(c, Colors.black, by)!;

    if (!plain) {
      final x = w * 0.30;
      canvas.drawPath(
        Path()
          ..moveTo(x, h - 12)
          ..lineTo(x + 7 * u, h - 12)
          ..lineTo(x + 7 * u, h + NotebookCover.ribbon)
          ..lineTo(x + 3.5 * u, h + NotebookCover.ribbon - 4)
          ..lineTo(x, h + NotebookCover.ribbon)
          ..close(),
        Paint()..color = style.elastic,
      );
    }

    // Shadow, back cover, pages.
    canvas.drawRRect(
      _shape(w, h, 13 * u).shift(Offset(2 * u, 5 * u)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * u),
    );
    canvas.drawRRect(
      _shape(w, h, 13 * u),
      Paint()..color = shade(style.cover, 0.18),
    );
    canvas.drawRRect(
      _shape(w - 2 * u, h - 2 * u, 11 * u),
      Paint()..color = _paper,
    );
    if (!plain) {
      final edge = Paint()
        ..color = Colors.black.withValues(alpha: 0.16)
        ..strokeWidth = 0.4;
      for (var i = 0; i < 2; i++) {
        final y = h - 2.7 * u - i * 1.1 * u;
        canvas.drawLine(Offset(4 * u, y), Offset(w - 12 * u, y), edge);
      }
    }
  }

  void _paintFront(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final u = w / 170;
    // Front cover.
    final front = _shape(w, h - 4.5 * u, 13 * u);
    final rect = front.outerRect;
    canvas.save();
    canvas.clipRRect(front);
    canvas.drawRect(rect, Paint()..color = style.cover);
    if (!plain) canvas.drawRect(rect, Paint()..shader = _grain);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          [
            Colors.white.withValues(alpha: 0.13),
            Colors.transparent,
            Colors.black.withValues(alpha: 0.10),
          ],
          const [0, 0.5, 1],
        ),
    );
    if (!plain) {
      final band = bandOf(size);
      canvas.drawRect(
        band.shift(Offset(0, u)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.28)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.5 * u),
      );
      canvas.drawRect(band, Paint()..color = _paper);
    }
    // Spine: a soft fold, over the band as well.
    final fold = Rect.fromLTWH(0, 0, 18 * u, h);
    canvas.drawRect(
      fold,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(18 * u, 0),
          [
            Colors.black.withValues(alpha: 0.18),
            Colors.white.withValues(alpha: 0.10),
            Colors.black.withValues(alpha: 0.04),
            Colors.black.withValues(alpha: 0.26),
            Colors.white.withValues(alpha: 0.12),
            Colors.transparent,
          ],
          const [0, 0.42, 0.75, 0.86, 0.95, 1],
        ),
    );
    canvas.restore();
    canvas.drawRRect(
      front.deflate(0.4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = Colors.white.withValues(alpha: 0.14),
    );
  }

  /// Leather grain: one small tile drawn once and repeated on every cover.
  static final ui.Shader _grain = () {
    const side = 160;
    final random = math.Random(7);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final darkDot = Paint()..color = Colors.black.withValues(alpha: 0.06);
    final lightDot = Paint()..color = Colors.white.withValues(alpha: 0.045);
    for (var i = 0; i < 5200; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * side, random.nextDouble() * side),
        0.5 + random.nextDouble() * 0.7,
        random.nextBool() ? darkDot : lightDot,
      );
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(side, side);
    picture.dispose();
    // Half size: the grain stays fine on dense screens.
    final scale = Matrix4.diagonal3Values(0.5, 0.5, 1).storage;
    return ui.ImageShader(image, TileMode.repeated, TileMode.repeated, scale);
  }();

  @override
  bool shouldRepaint(_NotebookPainter old) =>
      old.style != style || old.plain != plain || old.part != part;
}
