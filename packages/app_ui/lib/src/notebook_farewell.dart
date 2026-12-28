import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app_ui/src/leaf.dart';
import 'package:app_ui/src/notebook_cover.dart';
import 'package:app_ui/src/theme.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// How a deleted notebook goes away: its elastic slips off, the cover falls
/// open, a gust takes the pages one after the other, and what is left loses
/// its balance and drops.
///
/// Everything is painted over the app, from one clock; nothing is built or
/// laid out while it moves, and touches go through.
abstract final class NotebookFarewell {
  static const duration = Duration(milliseconds: 2700);

  /// When the place on the shelf is free, for the others to take it.
  static const Curve makesRoom = Interval(
    _Moments.fall / _Moments.end,
    (_Moments.fall + 0.5) / _Moments.end,
    curve: Cubic(0.3, 0.1, 0.2, 1),
  );

  /// Plays it for the notebook lying at [place] on the screen. The copy is
  /// there from the next frame: the original must leave in that same one.
  static void play(
    BuildContext context, {
    required int songbookId,
    required String title,
    required String songsLabel,
    required Rect place,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    final themes = InheritedTheme.capture(from: context, to: overlay.context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: ExcludeSemantics(
          child: themes.wrap(
            _Farewell(
              songbookId: songbookId,
              title: title,
              songsLabel: songsLabel,
              place: place,
              onGone: () => entry
                ..remove()
                ..dispose(),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
  }
}

/// In seconds from the start.
abstract final class _Moments {
  static const pull = 0.10;
  static const snap = 0.34;
  static const slack = 0.10;
  static const open = 0.34;
  static const opening = 0.46;
  static const leaves = 0.58;
  static const between = 0.065;
  static const peel = 0.20;
  static const tip = 1.18;
  static const fall = 1.46;
  static const fade = 2.35;
  static const end = 2.7;
}

class _Farewell extends StatefulWidget {
  const new({
    required this.songbookId,
    required this.title,
    required this.songsLabel,
    required this.place,
    required this.onGone,
  });

  final int songbookId;
  final String title;
  final String songsLabel;
  final Rect place;
  final VoidCallback onGone;

  @override
  State<_Farewell> createState() => _FarewellState();
}

class _FarewellState extends State<_Farewell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  _Pages? _pages;

  /// The paper of a notebook is as light in the dark.
  late final ui.Image _face = printedLeaf(
    _Pages.sizeIn(widget.place) * 2.4,
    AppColors.light.copyWith(page: const Color(0xFFF9F3E7)),
    dark: false,
    seed: 3,
  );
  var _snapped = false;
  var _fallen = false;

  @override
  void initState() {
    super.initState();
    _clock =
        AnimationController(vsync: this, duration: NotebookFarewell.duration)
          ..addListener(_onTick)
          ..addStatusListener((status) {
            if (status.isCompleted) widget.onGone();
          });
    _clock.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pages ??= _Pages(widget.place, MediaQuery.sizeOf(context));
  }

  void _onTick() {
    final t = _clock.value * _Moments.end;
    _pages!.advance(t);
    if (!_snapped && t >= _Moments.snap) {
      _snapped = true;
      unawaited(HapticFeedback.lightImpact());
    }
    if (!_fallen && t >= _Moments.fall) {
      _fallen = true;
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _face.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    NotebookCover piece(NotebookPart part) => NotebookCover(
      songbookId: widget.songbookId,
      title: widget.title,
      songsLabel: widget.songsLabel,
      part: part,
    );
    return Flow(
      delegate: _FarewellFlow(_clock, widget.place),
      children: [
        piece(NotebookPart.block),
        piece(NotebookPart.front),
        NotebookLining(songbookId: widget.songbookId),
        CustomPaint(
          painter: _ElasticPainter(_clock, NotebookStyle.of(widget.songbookId)),
        ),
        CustomPaint(painter: _PagesPainter(_clock, _pages!, _face)),
      ],
    );
  }
}

double _progress(double t, double from, double time) =>
    ((t - from) / time).clamp(0.0, 1.0);

/// Puts the pieces of the notebook where they are at each moment.
class _FarewellFlow extends FlowDelegate {
  new(this.clock, this.place) : super(repaint: clock);

  final Animation<double> clock;
  final Rect place;

  static const _block = 0;
  static const _front = 1;
  static const _lining = 2;
  static const _elastic = 3;
  static const _pages = 4;

  /// Past the vertical: a cover lies flat on its back.
  static const double _openAngle = math.pi * 0.87;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(i == _pages ? constraints.biggest : place.size);

  @override
  void paintChildren(FlowPaintingContext context) {
    final t = clock.value * _Moments.end;
    final notebook = _notebook(t);
    final slipped = t >= _Moments.snap;
    // Once off the edge the elastic goes back behind the notebook.
    if (slipped && t < _Moments.snap + _Moments.slack) {
      context.paintChild(_elastic, transform: notebook);
    }
    context.paintChild(_block, transform: notebook);

    final turned = _turned(t);
    final cover = notebook.multiplied(
      Matrix4.translationValues(0, place.height / 2, 0)
        ..multiply(Matrix4.identity()..setEntry(3, 2, 0.22 / place.width))
        ..rotateY(turned)
        ..translateByDouble(0, -place.height / 2, 0, 1),
    );
    if (turned > math.pi / 2) {
      context
        ..paintChild(_lining, transform: cover)
        ..paintChild(_pages);
    } else {
      // The first page is already seen under the cover.
      if (turned > 0) context.paintChild(_pages);
      context.paintChild(_front, transform: cover);
    }
    if (!slipped) context.paintChild(_elastic, transform: notebook);
  }

  /// The cover falls on its back and bounces a little.
  static double _turned(double t) {
    final open = Curves.easeInOutSine.transform(
      _progress(t, _Moments.open, _Moments.opening),
    );
    final after = math.max(0, t - _Moments.open - _Moments.opening);
    final bounce = math.sin(after * 22).abs() * math.exp(-after * 9);
    return _openAngle * (open - 0.09 * bounce);
  }

  /// The notebook trembles while the pages go, tips over on the corner of its
  /// spine, pulled by the open cover, then falls.
  Matrix4 _notebook(double t) {
    final still = Matrix4.translationValues(place.left, place.top, 0);
    if (t < _Moments.leaves) return still;
    const tipping = _Moments.fall - _Moments.tip;
    final tip = _progress(t, _Moments.tip, tipping);
    final falling = math.max<double>(0, t - _Moments.fall);
    final gust = math.sin(
      math.pi * _progress(t, _Moments.leaves, tipping + 0.35),
    );
    // The turn goes on in the air at the speed it had when it let go.
    final angle =
        0.008 * math.sin(t * 46) * gust -
        0.30 * tip * tip -
        0.60 / tipping * falling;
    final w = place.width;
    return still
      ..translateByDouble(-0.7 * w * falling, 12 * w * falling * falling, 0, 1)
      ..translateByDouble(0, place.height, 0, 1)
      ..rotateZ(angle)
      ..translateByDouble(0, -place.height, 0, 1);
  }

  @override
  bool shouldRelayout(_FarewellFlow old) => old.place != place;

  @override
  bool shouldRepaint(_FarewellFlow old) =>
      old.clock != clock || old.place != place;
}

/// The elastic is drawn aside, slips off the edge and snaps back.
class _ElasticPainter extends CustomPainter {
  new(this.clock, this.style) : super(repaint: clock);
  final Animation<double> clock;
  final NotebookStyle style;

  static const _reach = 0.24;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value * _Moments.end;
    final back = _progress(t, _Moments.snap, _Moments.slack);
    if (back == 1) return;
    final pull = Curves.easeInOutCubic.transform(
      _progress(t, _Moments.pull, _Moments.snap - _Moments.pull),
    );
    paintElastic(canvas, size, style, pull: _reach * pull * (1 - back));
  }

  @override
  bool shouldRepaint(_ElasticPainter old) =>
      old.clock != clock || old.style != style;
}

/// The pages in the air. Each is a sheet that bends, pushed by a gust, pulled
/// down by its weight and held by the air: a lot when it moves flat, little
/// when it moves edgewise. That difference is what makes paper swing.
class _Pages {
  new(Rect place, this.screen)
    : origin = place.topLeft + Offset(0, place.height / 2 - place.width / 85),
      size = sizeIn(place) {
    final random = math.Random(5);
    // Towards the side of the screen with more room.
    final side = place.center.dx > screen.width / 2 ? -1.0 : 1.0;
    for (var i = 0; i < count; i++) {
      sheets.add(
        _Sheet(
          starts: _Moments.leaves + i * _Moments.between,
          windX: side * (i.isEven ? 7.0 : 1.5) + random.nextDouble() * 5 - 2.5,
          windY: -(9 + random.nextDouble() * 6),
          spinX: (random.nextDouble() - 0.5) * 9,
          spinZ: (random.nextDouble() - 0.5) * 3.4,
          offX: (random.nextDouble() - 0.5) * 1.6,
          offY: (random.nextDouble() - 0.5) * 1.6,
        ),
      );
    }
  }

  static const count = 9;
  static const double _step = 1 / 120;

  /// Of a page, inside the notebook at [place].
  static Size sizeIn(Rect place) =>
      Size(place.width * 0.955, place.height * 0.945);

  final Size screen;

  /// The middle of the spine: from there the eye looks.
  final Offset origin;
  final Size size;
  double get width => size.width;
  double get height => size.height;
  final List<_Sheet> sheets = [];
  double _time = _Moments.leaves;

  void advance(double t) {
    // Steps of one length: the flight is the same at any frame rate.
    while (_time + _step <= t) {
      _time += _step;
      for (final sheet in sheets) {
        sheet.step(_time, _step);
      }
    }
  }
}

/// Lengths are in widths of a page, x to the right, y down and z towards the
/// eye.
class _Sheet {
  new({
    required this.starts,
    required this.windX,
    required this.windY,
    required this.spinX,
    required this.spinZ,
    required this.offX,
    required this.offY,
  });

  final double starts;
  final double windX;
  final double windY;
  final double spinX;
  final double spinZ;

  /// How far from its middle the air pushes: makes it turn.
  final double offX;
  final double offY;

  bool started = false;
  bool free = false;

  // The middle of the sheet.
  double x = 0.5;
  double y = 0;
  double z = 0;
  double _vx = 0;
  double _vy = 0;
  double _vz = 0;

  /// Turn around the spine, the horizontal and the eye.
  double yaw = 0;
  double pitch = 0;
  double roll = 0;
  double _yawing = 0;
  double _pitching = 0;
  double _rolling = 0;

  /// Angle between the two sides.
  double bend = 0;

  static const _weight = 9.0;
  static const _flat = 7.5;
  static const _edge = 0.9;

  void step(double t, double dt) {
    if (t < starts) return;
    started = true;
    final peel = _progress(t, starts, _Moments.peel);
    if (!free) {
      // Held by the spine: the outer side is lifted first.
      final outer = math.pow(peel, 1.7) * 2.25;
      final inner = math.pow(peel, 3) * 1.25;
      yaw = (outer + inner) / 2;
      bend = outer - inner;
      x = z = 0;
      for (var i = 0; i < 8; i++) {
        // Every piece carries along all that comes after it.
        final a = inner + bend * (i + 0.5) / 8;
        x += math.cos(a) / 8 * (7.5 - i) / 8;
        z += math.sin(a) / 8 * (7.5 - i) / 8;
      }
      if (peel < 1) return;
      free = true;
      _vx = windX * 0.25;
      _vy = windY * 0.35;
      _vz = 0.3;
      _yawing = 2.4;
      _pitching = spinX;
      _rolling = spinZ;
    }

    final flying = t - starts - _Moments.peel;
    final gust = math.exp(-flying * 2.6);
    // The side of the sheet, as the yaw, the pitch and the roll leave it.
    final nx0 = -math.sin(yaw);
    final nz0 = math.cos(yaw);
    final ny1 = -nz0 * math.sin(pitch);
    final nz = nz0 * math.cos(pitch);
    final nx = nx0 * math.cos(roll) - ny1 * math.sin(roll);
    final ny = nx0 * math.sin(roll) + ny1 * math.cos(roll);
    // Against the air.
    final rx = _vx - windX * gust;
    final ry = _vy - windY * gust;
    final rz = _vz - 0.3 * gust;
    final across = rx * nx + ry * ny + rz * nz;
    _vx -= (_edge * rx + (_flat - _edge) * across * nx) * dt;
    _vy += (_weight - _edge * ry - (_flat - _edge) * across * ny) * dt;
    // Not into the eye, nor far behind the shelf.
    _vz -= (_edge * rz + (_flat - _edge) * across * nz + z * 9) * dt;
    x += _vx * dt;
    y += _vy * dt;
    z += _vz * dt;

    _yawing += (-across * offX * 5 - _yawing * 1.5) * dt;
    _pitching += (-across * offY * 5 - _pitching * 1.5) * dt;
    _rolling -= _rolling * 0.8 * dt;
    yaw += _yawing * dt;
    pitch += _pitching * dt;
    roll += _rolling * dt;
    // The air bends it while it pushes.
    final to = (-across * 0.32).clamp(-1.5, 1.5);
    bend += (to - bend) * 9 * dt;
  }
}

class _PagesPainter extends CustomPainter {
  new(this.clock, this.pages, this.face)
    : _shader = ui.ImageShader(
        face,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.medium,
      ),
      super(repaint: clock);

  final Animation<double> clock;
  final _Pages pages;
  final ui.Image face;
  final ui.Shader _shader;

  static const _strips = 12;
  static const _rows = 5;
  static const int _cells = _strips * _rows;

  // One set for all the sheets, filled again at every frame.
  final Float32List _positions = Float32List(_Pages.count * _cells * 8);
  final Float32List _texture = Float32List(_Pages.count * _cells * 8);
  final Int32List _colors = Int32List(_Pages.count * _cells * 4);
  static final Uint16List _indices = () {
    final indices = Uint16List(_Pages.count * _cells * 6);
    for (var i = 0; i < _Pages.count * _cells; i++) {
      final q = i * 4;
      indices.setAll(i * 6, [q, q + 1, q + 2, q + 1, q + 3, q + 2]);
    }
    return indices;
  }();

  // The corners of one sheet.
  final Float64List _px = Float64List((_strips + 1) * (_rows + 1));
  final Float64List _py = Float64List((_strips + 1) * (_rows + 1));
  final _light = Float64List(_strips + 1);
  final _depth = Float64List(_strips + 1);

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value * _Moments.end;
    final alpha = 1 - _progress(t, _Moments.fade, _Moments.end - _Moments.fade);
    if (alpha == 0) return;
    var cells = 0;
    // The first to go is on top. Of those still bound only the next is seen.
    var next = 0;
    while (next < _Pages.count - 1 && pages.sheets[next].started) {
      next++;
    }
    for (var i = next; i >= 0; i--) {
      cells = _add(pages.sheets[i], cells, alpha);
    }
    if (cells == 0) return;
    final vertices = ui.Vertices.raw(
      VertexMode.triangles,
      Float32List.sublistView(_positions, 0, cells * 8),
      textureCoordinates: Float32List.sublistView(_texture, 0, cells * 8),
      colors: Int32List.sublistView(_colors, 0, cells * 4),
      indices: Uint16List.sublistView(_indices, 0, cells * 6),
    );
    canvas.drawVertices(
      vertices,
      BlendMode.modulate,
      Paint()..shader = _shader,
    );
    vertices.dispose();
  }

  int _add(_Sheet s, int first, double alpha) {
    final aspect = pages.height / pages.width;
    // Off the screen for good.
    if (pages.origin.dy + (s.y - aspect) * pages.width > pages.screen.height) {
      return first;
    }
    final (cosP, sinP) = (math.cos(s.pitch), math.sin(s.pitch));
    final (cosR, sinR) = (math.cos(s.roll), math.sin(s.roll));

    // The curve of the sheet, around its middle.
    var (cx, cz) = (0.0, 0.0);
    final xs = _curveX;
    final zs = _curveZ;
    xs[0] = zs[0] = 0;
    for (var i = 0; i < _strips; i++) {
      final a = s.yaw + s.bend * ((i + 0.5) / _strips - 0.5);
      xs[i + 1] = xs[i] + math.cos(a) / _strips;
      zs[i + 1] = zs[i] + math.sin(a) / _strips;
      cx += (xs[i] + xs[i + 1]) / 2 / _strips;
      cz += (zs[i] + zs[i + 1]) / 2 / _strips;
    }
    if (!s.free) {
      // Bound, it turns around the spine.
      cx = s.x;
      cz = s.z;
    }
    for (var i = 0; i <= _strips; i++) {
      final lx = xs[i] - cx;
      final lz = zs[i] - cz;
      final a = s.yaw + s.bend * (i / _strips - 0.5);
      // Light from above, on the left, towards the page.
      final n = (-math.sin(a), math.cos(a));
      final ny = -n.$2 * sinP;
      _light[i] =
          (n.$1 * cosR - ny * sinR) * -0.30 +
          (n.$1 * sinR + ny * cosR) * -0.42 +
          n.$2 * cosP * 0.86;
      _depth[i] = lz * cosP;
      for (var row = 0; row <= _rows; row++) {
        final ly = (row / _rows - 0.5) * aspect;
        final y1 = ly * cosP - lz * sinP;
        final z1 = ly * sinP + lz * cosP + s.z;
        final x2 = lx * cosR - y1 * sinR + s.x;
        final y2 = lx * sinR + y1 * cosR + s.y;
        final k = pages.width / (1 - math.min(z1, 1.6) * 0.24);
        final at = i * (_rows + 1) + row;
        _px[at] = pages.origin.dx + x2 * k;
        _py[at] = pages.origin.dy + y2 * k;
      }
    }

    // Of the two sides, the farther is painted first.
    final forwards = _depth[0] <= _depth[_strips];
    final opacity = (alpha * 255).round();
    int tint(double light, {required bool back}) {
      final lit = back ? -light : light;
      final v = ((0.76 + 0.28 * lit.clamp(0.0, 1.0)).clamp(0.0, 1.0) * 255)
          .round();
      return opacity << 24 | v << 16 | v << 8 | v;
    }

    var cell = first;
    for (var n = 0; n < _strips; n++) {
      final i = forwards ? n : _strips - 1 - n;
      for (var row = 0; row < _rows; row++, cell++) {
        final a = i * (_rows + 1) + row;
        final b = a + _rows + 1;
        // Which side is seen: the way its corners go around.
        final back =
            (_px[b] - _px[a]) * (_py[a + 1] - _py[a]) -
                (_py[b] - _py[a]) * (_px[a + 1] - _px[a]) <
            0;
        final p = cell * 8;
        _positions[p] = _px[a];
        _positions[p + 1] = _py[a];
        _positions[p + 2] = _px[b];
        _positions[p + 3] = _py[b];
        _positions[p + 4] = _px[a + 1];
        _positions[p + 5] = _py[a + 1];
        _positions[p + 6] = _px[b + 1];
        _positions[p + 7] = _py[b + 1];
        // Printed on both sides: from the back it reads the other way.
        final left = face.width * i / _strips;
        final right = face.width * (i + 1) / _strips;
        final u0 = back ? face.width - left : left;
        final u1 = back ? face.width - right : right;
        final v0 = face.height * row / _rows;
        final v1 = face.height * (row + 1) / _rows;
        _texture[p] = _texture[p + 4] = u0;
        _texture[p + 2] = _texture[p + 6] = u1;
        _texture[p + 1] = _texture[p + 3] = v0;
        _texture[p + 5] = _texture[p + 7] = v1;
        final c = cell * 4;
        _colors[c] = _colors[c + 2] = tint(_light[i], back: back);
        _colors[c + 1] = _colors[c + 3] = tint(_light[i + 1], back: back);
      }
    }
    return cell;
  }

  final _curveX = Float64List(_strips + 1);
  final _curveZ = Float64List(_strips + 1);

  @override
  bool shouldRepaint(_PagesPainter old) =>
      old.clock != clock || old.pages != pages || old.face != face;
}
