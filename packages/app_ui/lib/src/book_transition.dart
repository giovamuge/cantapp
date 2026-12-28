import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app_ui/src/arriving_controls.dart';
import 'package:app_ui/src/back_edge.dart';
import 'package:app_ui/src/book_paper.dart';
import 'package:app_ui/src/leaf.dart';
import 'package:app_ui/src/notebook_cover.dart';
import 'package:app_ui/src/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A notebook about to be opened: what its cover shows and where it lies.
class BookOpening {
  new({
    required this.songbookId,
    required this.title,
    required this.songsLabel,
    required this.from,
    this.pressed = true,
  });

  final int songbookId;
  final String title;
  final String songsLabel;

  /// The cover's place on screen when it is opened.
  final Rect? from;

  /// Whether the cover is under the finger, and so a little smaller.
  final bool pressed;

  /// Size of a cover under the finger: from there it takes off.
  static const pressedScale = 0.93;

  /// How far the open songbook has left the shelf, from 0 to 1: the tab bar
  /// makes way for it.
  static final progress = ValueNotifier<double>(0);

  /// The songbook off the shelf: its place stays empty.
  static final away = ValueNotifier<int?>(null);

  /// Prints the leaves ahead, so that it costs no frames when one opens.
  static void prepare(BuildContext context) => _Leaves.of(context);

  /// Where the songbooks on the shelf are, to put them back.
  static final places = <int, Rect? Function()>{};
}

/// A page that opens as the notebook it comes from: the cover grows to fill
/// the screen while it turns on its spine, and the page is what lies inside.
/// Going back closes it and puts it back in its place; the back swipe turns
/// its last leaf under the finger. Without an [opening] (a link) it is an
/// ordinary page of the platform.
class BookPage extends Page<void> {
  const new({super.key, required this.child, this.opening});
  final Widget child;
  final BookOpening? opening;

  @override
  Route<void> createRoute(BuildContext context) => _BookRoute(this);
}

/// The printed leaves, the same for every notebook: drawn once for each size
/// of the screen and look, and kept.
abstract final class _Leaves {
  static (Size, bool)? _look;
  static List<ui.Image> _images = const [];

  static List<ui.Image> of(BuildContext context) {
    final look = (
      MediaQuery.sizeOf(context),
      Theme.of(context).brightness == Brightness.dark,
    );
    if (look == _look) return _images;
    final old = _images;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final image in old) {
        image.dispose();
      }
    });
    _look = look;
    final colors = BookPaperTheme.colorsOf(context);
    return _images = [
      for (final seed in const [3, 8])
        printedLeaf(look.$1, colors, dark: look.$2, seed: seed),
    ];
  }
}

class _BookRoute extends PageRoute<void>
    with MaterialRouteTransitionMixin<void>, BackEdgeRoute<void> {
  new(BookPage page) : _opening = page.opening, super(settings: page);

  final BookOpening? _opening;
  Rect? _place;
  Size? _placeScreen;
  static bool get _reducedMotion => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  @override
  bool get maintainState => true;

  @override
  Widget buildContent(BuildContext context) => (settings as BookPage).child;

  @override
  Duration get transitionDuration => _opening == null
      ? super.transitionDuration
      : _reducedMotion
      ? Duration.zero
      : const Duration(milliseconds: 1100);

  @override
  Duration get reverseTransitionDuration => _opening == null
      ? super.reverseTransitionDuration
      : _reducedMotion
      ? Duration.zero
      : const Duration(milliseconds: 860);

  // The shelf stays still under the notebook, instead of sliding aside.
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      _opening == null && super.canTransitionFrom(previousRoute);

  bool get _isBook => _opening?.from != null;

  /// The swipe of the platform would slide a page: here a notebook closes.
  @override
  bool get popGestureEnabled => !_isBook && super.popGestureEnabled;

  @override
  void onHeld() {
    _located = false;
    _locate();
  }

  @override
  double followFinger(double across) =>
      _OpeningBook.lastLeafAt(leafFollowing(across));

  @override
  void install() {
    super.install();
    if (_opening == null) return;
    animation!
      ..addStatusListener(_onStatus)
      ..addListener(_onTick);
    final from = _opening.from;
    final scale = _opening.pressed ? BookOpening.pressedScale : 1.0;
    _place = from == null
        ? null
        : Rect.fromCenter(
            center: from.center,
            width: from.width * scale,
            height: from.height * scale,
          );
    _measure();
  }

  @override
  void dispose() {
    final opening = _opening;
    // Removed without going back, by a link for example: the shelf is
    // rebuilt after this frame.
    if (opening != null && BookOpening.away.value == opening.songbookId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _backOnShelf());
    }
    super.dispose();
  }

  void _backOnShelf() {
    BookOpening.away.value = null;
    BookOpening.progress.value = 0;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.reverse) {
      _located = false;
      _locate();
    }
    if (status == AnimationStatus.dismissed) _backOnShelf();
  }

  void _onTick() {
    // The first frame is laid out offstage, with the animation reported as
    // finished: taking it for real, the tab bar would jump away and back.
    if (offstage || animation!.isDismissed) return;
    if (!_located) _locate();
    BookOpening.away.value = _opening!.songbookId;
    BookOpening.progress.value = animation!.value;
  }

  /// Whether the way back is known. A shelf never shown before, as after an
  /// import, takes some frames to fill; the place matters only once the
  /// notebook, closing, begins to shrink.
  var _located = true;

  void _locate() {
    final from = _opening!.from;
    if (from == null) return;
    _measure();
    final place = BookOpening.places[_opening.songbookId]?.call();
    if (place != null) {
      _place = place;
      _located = true;
    } else if (animation!.value <= _OpeningBook.shrinksFrom &&
        _placeScreen != null) {
      // Further down the shelf, out of sight.
      _place = Rect.fromLTWH(
        20,
        _placeScreen!.height + 40,
        from.width,
        from.height,
      );
      _located = true;
    }
  }

  void _measure() {
    _placeScreen = navigator == null
        ? null
        : MediaQuery.maybeSizeOf(navigator!.context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!_isBook) {
      return super.buildTransitions(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    return whenCovered(
      context,
      secondaryAnimation,
      _OpeningBook(
        offstage: offstage,
        animation: animation,
        place: _place!,
        opening: _opening!,
        leaves: _Leaves.of,
        child: BackEdge(route: this, child: child),
      ),
    );
  }
}

class _OpeningBook extends StatelessWidget {
  const new({
    required this.offstage,
    required this.animation,
    required this.place,
    required this.opening,
    required this.leaves,
    required this.child,
  });

  /// Laid out for the first time, not shown yet: the animation claims to be
  /// over.
  final bool offstage;
  final Animation<double> animation;
  final Rect place;
  final BookOpening opening;
  final List<ui.Image> Function(BuildContext) leaves;
  final Widget child;

  /// Every edge goes straight from its place on the shelf to the edge of the
  /// screen, while the cover turns.
  static const _grow = Interval(
    0,
    shrinksFrom,
    curve: Cubic(0.35, 0.1, 0.3, 1),
  );

  /// The spine gets there first, before the cover is upright: past that the
  /// inside of the cover would be seen beside the page, as a pale strip.
  static const _slide = Interval(0, 0.38, curve: Cubic(0.35, 0.1, 0.3, 1));

  /// Above this point the notebook fills the screen.
  static const shrinksFrom = 0.68;
  static const _turn = Interval(0.04, shrinksFrom, curve: Curves.easeInOutSine);

  /// The pages run after the cover, one behind the other.
  static const _leafCount = 2;
  static double _leafAt(double t, int i) =>
      ((t - _leafFrom(i)) / _leafTime).clamp(0, 1);
  static double _leafFrom(int i) => 0.30 + i * 0.16;
  static const _leafTime = 0.54;

  /// When the last leaf, the first to turn back, is at [leaf].
  static double lastLeafAt(double leaf) =>
      _leafFrom(_leafCount - 1) + leaf * _leafTime;

  /// Past the vertical: a cover lies flat on its back.
  static const double _openAngle = math.pi * 0.86;

  @override
  Widget build(BuildContext context) {
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final cover = SizedBox.fromSize(
      size: place.size,
      child: Material(
        type: MaterialType.transparency,
        child: RepaintBoundary(
          child: NotebookCover(
            songbookId: opening.songbookId,
            title: opening.title,
            songsLabel: opening.songsLabel,
          ),
        ),
      ),
    );
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        final moving = t < 1;
        final grow = moving ? _grow.transform(t) : 1.0;
        final turn = moving ? _turn.transform(t) : 1.0;
        final leaf = moving ? _leafAt(t, _leafCount - 1) : 1.0;
        final slide = moving ? _slide.transform(t) : 1.0;
        final open = Rect.lerp(place, screen, grow)!;
        final page = Rect.fromLTRB(
          place.left * (1 - slide),
          open.top,
          open.right,
          open.bottom,
        );
        final scale = page.width / screen.width;
        final radius = Radius.circular(
          12 * (1 - grow) / (scale == 0 ? 1 : scale),
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            if (moving) ...[
              // The rest of the shelf steps back.
              ColoredBox(
                color: context.colors.page.withValues(alpha: 0.85 * grow),
              ),
              Positioned.fromRect(
                rect: page,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        // None at either end, where the notebook lies on
                        // the shelf with its own.
                        color: Colors.black.withValues(
                          alpha: 0.6 * grow * (1 - grow),
                        ),
                        blurRadius: 24,
                        offset: const Offset(3, 10),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            // The page, laid out once at full size and only scaled. The key
            // keeps its state while what surrounds it comes and goes.
            Transform(
              key: const ValueKey('page'),
              transform: Matrix4.identity()
                ..translateByDouble(page.left, page.top, 0, 1)
                ..scaleByDouble(scale, scale, 1, 1),
              child: ClipRRect(
                clipBehavior: moving ? Clip.antiAlias : Clip.none,
                clipper: _PageClip(
                  RRect.fromRectAndCorners(
                    Rect.fromLTWH(0, 0, screen.width, page.height / scale),
                    topRight: radius,
                    bottomRight: radius,
                  ),
                ),
                child: PageSettled(
                  settled: !moving && !offstage,
                  child: child!,
                ),
              ),
            ),
            if (moving) ...[
              // Shade of the cover on the page, lifting as it opens.
              Positioned.fromRect(
                rect: page,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.34 * (1 - leaf)),
                          Colors.black.withValues(alpha: 0.10 * (1 - leaf)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: BookPaperTheme(
                    child: Builder(
                      builder: (context) => CustomPaint(
                        painter: _LeavesPainter(leaves(context), page, t),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                child: _cover(cover, page, turn * _openAngle),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _cover(Widget cover, Rect page, double angle) {
    // Always as large as the page it covers, hinged on its left edge. The
    // screen is narrower than a notebook: the turn hides the difference.
    final scale = page.width / place.width;
    final fromInside = angle > math.pi / 2;
    final perspective = Matrix4.identity()..setEntry(3, 2, 0.22 / place.width);
    final transform = Matrix4.identity()
      ..translateByDouble(page.left, page.top, 0, 1)
      ..scaleByDouble(scale, page.height / place.height, scale, 1)
      ..translateByDouble(0, place.height / 2, 0, 1)
      ..multiply(perspective)
      ..rotateY(angle)
      ..translateByDouble(0, -place.height / 2, 0, 1);
    return IgnorePointer(
      child: Transform(
        transform: transform,
        child: fromInside
            ? SizedBox.fromSize(
                size: place.size,
                child: NotebookLining(songbookId: opening.songbookId),
              )
            : cover,
      ),
    );
  }
}

class _PageClip extends CustomClipper<RRect> {
  const new(this.shape);
  final RRect shape;

  @override
  RRect getClip(Size size) => shape;

  @override
  bool shouldReclip(_PageClip old) => old.shape != shape;
}

class _LeavesPainter extends CustomPainter {
  const new(this.leaves, this.page, this.t);
  final List<ui.Image> leaves;
  final Rect page;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = _OpeningBook._leafCount - 1; i >= 0; i--) {
      paintLeaf(
        canvas,
        page,
        leaves[i % leaves.length],
        _OpeningBook._leafAt(t, i),
      );
    }
  }

  @override
  bool shouldRepaint(_LeavesPainter old) => old.t != t || old.page != page;
}
