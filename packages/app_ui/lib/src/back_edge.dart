import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// A page with its own way to leave, that the back swipe plays under the
/// finger instead of sliding the page as the platform does.
mixin BackEdgeRoute<T> on PageRoute<T> {
  /// Where the animation is with the finger [across] the page, from 0 at the
  /// left edge to 1.
  double followFinger(double across);

  /// The finger took hold of the page.
  void onHeld() {}

  /// Let go on the way back: the page is being popped, at its usual pace.
  void finishGoingBack() {}

  /// [child] with only what the platform does to a page when another one
  /// covers it. The way Android has by default changes what wraps a page as
  /// soon as a finger takes hold of it: the page would lose the finger.
  Widget whenCovered(
    BuildContext context,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final theme = Theme.of(context);
    final platform = theme.pageTransitionsTheme.builders[theme.platform];
    return switch (platform) {
      null || PredictiveBackPageTransitionsBuilder() =>
        const FadeForwardsPageTransitionsBuilder(),
      _ => platform,
    }.buildTransitions(
      this,
      context,
      kAlwaysCompleteAnimation,
      secondaryAnimation,
      child,
    );
  }

  bool get _canGoBack =>
      isCurrent &&
      !isFirst &&
      animation!.isCompleted &&
      popDisposition != RoutePopDisposition.doNotPop &&
      !navigator!.userGestureInProgress;

  void _hold() {
    navigator!.didStartUserGesture();
    onHeld();
  }

  void _follow(double across) =>
      controller!.value = followFinger(across).clamp(0.0, 0.999);

  void _letGo({required bool back}) {
    final navigator = this.navigator!;
    final controller = this.controller!;
    if (back && isCurrent) {
      navigator.pop();
      if (controller.isAnimating) finishGoingBack();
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
}

/// The left edge, where a swipe takes hold of the page.
class BackEdge extends StatefulWidget {
  const new({super.key, required this.route, required this.child});
  final BackEdgeRoute<dynamic> route;
  final Widget child;

  @override
  State<BackEdge> createState() => _BackEdgeState();
}

class _BackEdgeState extends State<BackEdge> {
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
    widget.route._hold();
  }

  void _update(DragUpdateDetails details) {
    _across += details.primaryDelta! / context.size!.width;
    widget.route._follow(_across);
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
            if (widget.route._canGoBack) _drag.addPointer(event);
          },
        ),
      ),
    ],
  );
}
