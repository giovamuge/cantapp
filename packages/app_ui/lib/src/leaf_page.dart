import 'dart:ui' as ui;

import 'package:app_ui/src/arriving_controls.dart';
import 'package:app_ui/src/back_edge.dart';
import 'package:app_ui/src/book_paper.dart';
import 'package:app_ui/src/leaf.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// The page being left, as the sheet that turns over the next one.
class LeafTurn {
  new({required this.source, this.departingTop, this.departing});

  /// A [RepaintBoundary] around the page without its controls.
  final GlobalKey source;

  /// The controls of the page being left, placed as they are there: they go
  /// away on their own instead of turning with the paper.
  final Widget? departingTop;
  final Widget? departing;

  ui.Image? capture(double pixelRatio) {
    final boundary = source.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) return null;
    return boundary.toImageSync(pixelRatio: pixelRatio);
  }
}

/// A page reached by turning the one before it, and left by turning it back.
/// The back swipe turns the sheet, whose edge follows the finger. Without a
/// [turn] it is an ordinary page of the platform.
class LeafPage extends Page<void> {
  const new({super.key, required this.child, this.turn});
  final Widget child;
  final LeafTurn? turn;

  @override
  Route<void> createRoute(BuildContext context) =>
      _LeafRoute(this, View.of(context).devicePixelRatio);
}

class _LeafRoute extends PageRoute<void>
    with MaterialRouteTransitionMixin<void>, BackEdgeRoute<void> {
  new(LeafPage page, this._pixelRatio)
    : _turn = page.turn,
      super(settings: page) {
    _face.value = _turn?.capture(_pixelRatio);
  }

  final LeafTurn? _turn;
  final double _pixelRatio;
  final _face = ValueNotifier<ui.Image?>(null);
  bool _resting = false;

  static bool get _reducedMotion => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  @override
  bool get maintainState => true;

  @override
  Widget buildContent(BuildContext context) {
    final child = (settings as LeafPage).child;
    return _turn == null
        ? child
        : BookPaperTheme(child: BookSheet(child: child));
  }

  @override
  Duration get transitionDuration => _face.value == null
      ? super.transitionDuration
      : _reducedMotion
      ? Duration.zero
      : const Duration(milliseconds: 680);

  @override
  Duration get reverseTransitionDuration => _face.value == null
      ? super.reverseTransitionDuration
      : _reducedMotion
      ? Duration.zero
      : const Duration(milliseconds: 560);

  /// The swipe of the platform would slide a page: here a sheet turns.
  @override
  bool get popGestureEnabled => _face.value == null && super.popGestureEnabled;

  @override
  double followFinger(double across) => leafFollowing(across);

  @override
  void finishGoingBack() => controller!.animateBack(
    0,
    duration: reverseTransitionDuration * (0.35 + controller!.value),
    curve: Curves.easeOutCubic,
  );

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      _face.value == null && super.canTransitionFrom(previousRoute);

  @override
  void install() {
    super.install();
    if (_turn == null) return;
    animation!.addListener(() {
      if (animation!.isCompleted) {
        _resting = true;
      } else if (_resting) {
        // On its way back: the page below is painted again, take it as it
        // is now.
        _resting = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!isActive && animation == null) return;
          final fresh = _turn.capture(_pixelRatio);
          if (fresh == null) return;
          final old = _face.value;
          _face.value = fresh;
          old?.dispose();
        });
      }
    });
  }

  @override
  void dispose() {
    final face = _face.value;
    super.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      face?.dispose();
      _face.dispose();
    });
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (_face.value == null) {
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
      _Turning(
        offstage: offstage,
        animation: animation,
        face: _face,
        departingTop: _turn?.departingTop,
        departing: _turn?.departing,
        child: BackEdge(route: this, child: child),
      ),
    );
  }
}

class _Turning extends StatelessWidget {
  const new({
    required this.offstage,
    required this.animation,
    required this.face,
    required this.departingTop,
    required this.departing,
    required this.child,
  });

  /// Laid out for the first time, not shown yet: the animation claims to be
  /// over.
  final bool offstage;
  final Animation<double> animation;
  final ValueNotifier<ui.Image?> face;
  final Widget? departingTop;
  final Widget? departing;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value;
      final moving = t < 1;
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            foregroundPainter: moving ? _LeafPainter(animation, face) : null,
            child: PageSettled(settled: !moving && !offstage, child: child!),
          ),
          if (moving) ...[
            if (departingTop case final top?) _leaving(top, t, -90),
            if (departing case final bottom?) _leaving(bottom, t, 90),
          ],
        ],
      );
    },
  );

  static Widget _leaving(Widget controls, double t, double distance) =>
      IgnorePointer(
        child: ExcludeSemantics(
          child: Opacity(
            opacity: 1 - const Interval(0, 0.3).transform(t),
            child: Transform.translate(
              offset: Offset(
                0,
                distance *
                    const Interval(
                      0,
                      0.35,
                      curve: Curves.easeInCubic,
                    ).transform(t),
              ),
              child: controls,
            ),
          ),
        ),
      );
}

class _LeafPainter extends CustomPainter {
  new(this.t, this.face) : super(repaint: Listenable.merge([t, face]));
  final Animation<double> t;
  final ValueNotifier<ui.Image?> face;

  @override
  void paint(Canvas canvas, Size size) {
    final image = face.value;
    if (image != null) paintLeaf(canvas, Offset.zero & size, image, t.value);
  }

  @override
  bool shouldRepaint(_LeafPainter old) => old.t != t || old.face != face;
}
