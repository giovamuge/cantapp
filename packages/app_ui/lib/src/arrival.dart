import 'package:app_ui/src/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Lets its child in once, when it first appears: it rises a little and comes
/// into view, in a list one row after the other.
///
/// It only moves and fades what is already painted, and then stops: at rest
/// it costs nothing. Rows that come back while scrolling are simply there.
class Arrival extends StatefulWidget {
  const new({super.key, required this.child, this.index = 0});

  final Widget child;

  /// Place in the list; the rows below the first screen do not move.
  final int index;

  @override
  State<Arrival> createState() => _ArrivalState();
}

class _ArrivalState extends State<Arrival> with SingleTickerProviderStateMixin {
  static const _moving = 260;
  static const _wait = 24;
  static const _rows = 12;

  AnimationController? _controller;
  late Animation<double> _progress;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final scrolling =
        Scrollable.maybeOf(context)?.position.isScrollingNotifier.value ??
        false;
    if (scrolling ||
        widget.index >= _rows ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final wait = widget.index * _wait;
    final controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: wait + _moving),
    );
    _progress = controller.drive(
      CurveTween(
        curve: Interval(wait / (wait + _moving), 1, curve: Motion.enter),
      ),
    );
    _controller = controller;
    controller.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null) return widget.child;
    // At the end neither needs a layer any more.
    return FadeTransition(
      opacity: _progress,
      child: SlideTransition(
        position: _progress.drive(
          Tween(begin: const Offset(0, 0.22), end: Offset.zero),
        ),
        child: widget.child,
      ),
    );
  }
}
