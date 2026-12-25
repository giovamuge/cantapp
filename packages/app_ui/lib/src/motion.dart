import 'package:material_ui/material_ui.dart';

/// Durations and curves shared by every animation, so the app moves with one
/// rhythm. Durations collapse to zero when the system asks to reduce motion.
abstract final class Motion {
  /// Icon swaps, labels, small state changes.
  static const short = Duration(milliseconds: 150);

  /// Bars sliding, content cross-fades, sizes changing.
  static const medium = Duration(milliseconds: 250);

  static const Cubic enter = Curves.easeOutCubic;
  static const Cubic exit = Curves.easeInCubic;

  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Cross-fades and slightly scales its child whenever the child's key
/// changes: for icons and labels that switch state in place.
class SwapAnimation extends StatelessWidget {
  const new({super.key, required this.child});
  final Widget child;

  static Widget _transition(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.6, end: 1).animate(animation),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Motion.of(context, Motion.short),
    switchInCurve: Motion.enter,
    switchOutCurve: Motion.exit,
    transitionBuilder: _transition,
    child: child,
  );
}
