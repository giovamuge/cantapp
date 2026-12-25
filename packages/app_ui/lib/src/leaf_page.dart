import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app_ui/src/arriving_controls.dart';
import 'package:app_ui/src/book_paper.dart';
import 'package:app_ui/src/leaf.dart';
import 'package:flutter/gestures.dart';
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
    with MaterialRouteTransitionMixin<void> {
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

  bool get _canTurnBack =>
      isCurrent &&
      !isFirst &&
      animation!.isCompleted &&
      popDisposition != RoutePopDisposition.doNotPop &&
      !navigator!.userGestureInProgress;

  void _startTurningBack() => navigator!.didStartUserGesture();

  /// The finger is [across] the page, from 0 at the fold to 1.
  void _turnBack(double across) =>
      controller!.value = leafFollowing(across).clamp(0.0, 0.999);

  void _letGo({required bool back}) {
    final navigator = this.navigator!;
    final controller = this.controller!;
    if (back && isCurrent) {
      navigator.pop();
      if (controller.isAnimating) {
        controller.animateBack(
          0,
          duration: reverseTransitionDuration * (0.35 + controller.value),
          curve: Curves.easeOutCubic,
        );
      }
    } else {
      controller.animateTo(
        1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
    if (!controller.isAnimating) return navigator.didStopUserGesture();
    late final AnimationStatusListener stopped;
    stopped = (_) {
      controller.removeStatusListener(stopped);
      navigator.didStopUserGesture();
    };
    controller.addStatusListener(stopped);
  }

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
    return super.buildTransitions(
      context,
      kAlwaysCompleteAnimation,
      secondaryAnimation,
      _Turning(
        offstage: offstage,
        animation: animation,
        face: _face,
        departingTop: _turn?.departingTop,
        departing: _turn?.departing,
        child: _BackEdge(route: this, child: child),
      ),
    );
  }
}

/// The left edge, where a swipe takes hold of the sheet.
class _BackEdge extends StatefulWidget {
  const new({required this.route, required this.child});
  final _LeafRoute route;
  final Widget child;

  @override
  State<_BackEdge> createState() => _BackEdgeState();
}

class _BackEdgeState extends State<_BackEdge> {
  /// As wide as the one of the platform.
  static const _width = 20.0;

  /// In widths of the page for each second.
  static const _fling = 1.0;

  late final _drag = HorizontalDragGestureRecognizer(debugOwner: this)
    ..onStart = _start
    ..onUpdate = _update
    ..onEnd = ((details) => _end(details.velocity.pixelsPerSecond.dx))
    ..onCancel = (() => _end(0));
  bool _held = false;
  double _across = 0;

  void _start(DragStartDetails details) {
    _held = true;
    _across = 0;
    widget.route._startTurningBack();
  }

  void _update(DragUpdateDetails details) {
    _across += details.primaryDelta! / context.size!.width;
    widget.route._turnBack(_across);
  }

  void _end(double velocity) {
    if (!_held) return;
    _held = false;
    final speed = velocity / context.size!.width;
    widget.route._letGo(back: speed.abs() > _fling ? speed > 0 : _across > 0.5);
  }

  @override
  void dispose() {
    _drag.dispose();
    if (_held) {
      final navigator = widget.route.navigator;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator?.mounted ?? false) navigator!.didStopUserGesture();
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      widget.child,
      Positioned(
        left: 0,
        top: 0,
        bottom: 0,
        width: math.max(_width, MediaQuery.paddingOf(context).left),
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            if (widget.route._canTurnBack) _drag.addPointer(event);
          },
        ),
      ),
    ],
  );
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
