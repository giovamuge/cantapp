import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app_ui/src/book_paper.dart';
import 'package:app_ui/src/theme.dart';
import 'package:material_ui/material_ui.dart';

const _rows = 14;
const _strips = 32;

/// The angles of the free edge and of the part near the fold.
({double lead, double lag}) _bend(double t) {
  const end = math.pi * 0.96;
  return (
    lead: Curves.easeInOutSine.transform(math.min(1, t / 0.78)) * end,
    lag: Curves.easeInOutSine.transform(math.max(0, (t - 0.22) / 0.78)) * end,
  );
}

/// Where the free edge of the sheet is seen, in widths of the page.
double _edgeAt(double t) {
  final (:lead, :lag) = _bend(t);
  var x = 0.0;
  for (var i = 0; i < _strips; i++) {
    x += math.cos(lag + (lead - lag) * (i + 0.5) / _strips) / _strips;
  }
  return x;
}

/// How far the sheet has turned when its free edge is [across] the page: what
/// makes it follow a finger.
double leafFollowing(double across) {
  var low = 0.0;
  var high = 1.0;
  for (var i = 0; i < 12; i++) {
    final middle = (low + high) / 2;
    if (_edgeAt(middle) > across) {
      low = middle;
    } else {
      high = middle;
    }
  }
  return (low + high) / 2;
}

/// Paints a sheet of paper turning around the left edge of [page]. It bends:
/// the free edge, held by the fingers, goes ahead of the part near the fold.
/// At 0 it lies flat on the right, at 1 it has gone over to the left.
void paintLeaf(Canvas canvas, Rect page, ui.Image face, double t) {
  if (t >= 1 || page.isEmpty) return;
  const strips = _strips;
  final (:lead, :lag) = _bend(t);
  final depth = 0.24 / page.width;
  final middle = page.height / 2;

  // Cells and not whole strips: a triangle maps its texture flat, and on tall
  // ones the lines of text would come out jagged.
  const cells = strips * _rows;
  final positions = Float32List(cells * 8);
  final texture = Float32List(cells * 8);
  final colors = Int32List(cells * 4);
  final indices = Uint16List(cells * 6);

  var x = 0.0;
  var z = 0.0;
  final step = page.width / strips;
  (double, double, double) project(double x, double z) {
    final k = 1 / (1 - z * depth);
    return (page.left + x * k, page.top + middle - middle * k, page.height * k);
  }

  var from = project(0, 0);
  for (var i = 0; i < strips; i++) {
    final angle = lag + (lead - lag) * (i + 0.5) / strips;
    x += math.cos(angle) * step;
    z += math.sin(angle) * step;
    final to = project(x, z);
    final back = angle > math.pi / 2;
    final light = back
        ? 0.93 - 0.12 * math.sin(angle)
        : 1 - 0.17 * math.sin(angle);
    final v = (light * 255).round();
    final color = 0xFF000000 | v << 16 | v << 8 | v;
    // The back of the sheet is blank: a clean spot of the paper.
    final left = back ? face.width * 0.5 : face.width * i / strips;
    final right = back ? left : face.width * (i + 1) / strips;

    for (var row = 0; row < _rows; row++) {
      final cell = i * _rows + row;
      final top = row / _rows;
      final bottom = (row + 1) / _rows;
      final v0 = back ? 1.0 : face.height * top;
      final v1 = back ? 1.0 : face.height * bottom;
      positions.setAll(cell * 8, [
        from.$1, from.$2 + from.$3 * top, //
        to.$1, to.$2 + to.$3 * top,
        from.$1, from.$2 + from.$3 * bottom,
        to.$1, to.$2 + to.$3 * bottom,
      ]);
      texture.setAll(cell * 8, [left, v0, right, v0, left, v1, right, v1]);
      colors.fillRange(cell * 4, cell * 4 + 4, color);
      final q = cell * 4;
      indices.setAll(cell * 6, [q, q + 1, q + 2, q + 1, q + 3, q + 2]);
    }
    from = to;
  }

  // Shade cast on the page below, just past the free edge.
  final lift = math.sin(math.min(math.pi, (lead + lag) / 2));
  if (lift > 0.01 && from.$1 < page.right) {
    final shade = Rect.fromLTRB(
      math.max(page.left, from.$1 - 4),
      page.top,
      math.min(page.right, from.$1 + 90 * lift + 8),
      page.bottom,
    );
    if (shade.width > 1) {
      canvas.drawRect(
        shade,
        Paint()
          ..shader = ui.Gradient.linear(shade.centerLeft, shade.centerRight, [
            Colors.black.withValues(alpha: 0.20 * lift),
            Colors.black.withValues(alpha: 0),
          ]),
      );
    }
  }

  final vertices = ui.Vertices.raw(
    VertexMode.triangles,
    positions,
    textureCoordinates: texture,
    colors: colors,
    indices: indices,
  );
  canvas.drawVertices(
    vertices,
    BlendMode.modulate,
    Paint()
      ..shader = ui.ImageShader(
        face,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.medium,
      ),
  );
  vertices.dispose();
}

const _margin = 34.0;

/// A page of a songbook seen in passing, [bound] on its left side: lines of
/// words, a few chords.
ui.Image printedLeaf(
  Size size,
  AppColors colors, {
  required bool dark,
  required int seed,
  bool bound = true,
}) {
  const ratio = 1.5;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(ratio)
    ..drawRect(Offset.zero & size, Paint()..color = colors.page);
  final random = math.Random(seed);
  final ink = Paint()..color = colors.text.withValues(alpha: 0.20);
  final chord = Paint()..color = colors.accent.withValues(alpha: 0.34);
  void bar(double x, double y, double w, double h, Paint paint) =>
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(h / 2),
        ),
        paint,
      );

  /// Words of uneven length, up to [width].
  void words(double y, double width, double h, Paint paint) {
    var x = _margin;
    while (true) {
      final w = h * (2.2 + random.nextDouble() * 6);
      if (x + w > _margin + width) break;
      bar(x, y, w, h, paint);
      x += w + h * 1.1;
    }
  }

  final width = size.width - _margin * 2;
  words(
    96,
    width * 0.62,
    13,
    Paint()..color = colors.text.withValues(alpha: 0.42),
  );
  var y = 144.0;
  while (y < size.height - 90) {
    for (var line = 0; line < 4 && y < size.height - 70; line++) {
      final w = width * (0.55 + random.nextDouble() * 0.4);
      bar(_margin, y, 15, 6, chord);
      if (random.nextBool()) bar(_margin + w * 0.55, y, 15, 6, chord);
      words(y + 12, w, 5.5, ink);
      y += 31;
    }
    y += 22;
  }
  if (bound) BookFold.paintOn(canvas, size, dark: dark);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(
    (size.width * ratio).ceil(),
    (size.height * ratio).ceil(),
  );
  picture.dispose();
  return image;
}
