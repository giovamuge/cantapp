import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps every tab alive (scroll position, search, open screens) and moves
/// between them by fading through: the page left goes quickly, then the new one
/// comes in, growing very slightly. Tabs are not beside each other, so nothing
/// slides.
class BranchSwitcher extends StatefulWidget {
  const new({super.key, required this.currentIndex, required this.children});
  final int currentIndex;
  final List<Widget> children;

  @override
  State<BranchSwitcher> createState() => _BranchSwitcherState();
}

class _BranchSwitcherState extends State<BranchSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _move;
  late final Animation<double> _leaving;
  late final Animation<double> _entering;
  late final Animation<double> _growing;
  late int _from = widget.currentIndex;

  @override
  void initState() {
    super.initState();
    _move =
        AnimationController(
          vsync: this,
          value: 1,
          duration: const Duration(milliseconds: 240),
        )..addStatusListener((status) {
          if (status.isCompleted && mounted) setState(() {});
        });
    _leaving = _move.drive(
      Tween<double>(
        begin: 1,
        end: 0,
      ).chain(CurveTween(curve: const Interval(0, 0.35))),
    );
    _entering = _move.drive(
      CurveTween(curve: const Interval(0.25, 1, curve: Motion.enter)),
    );
    _growing = _move.drive(
      Tween<double>(
        begin: 0.98,
        end: 1,
      ).chain(CurveTween(curve: const Interval(0.25, 1, curve: Motion.enter))),
    );
  }

  @override
  void didUpdateWidget(BranchSwitcher old) {
    super.didUpdateWidget(old);
    if (old.currentIndex == widget.currentIndex) return;
    _from = old.currentIndex;
    // With reduced motion the new page is simply there.
    if (!MediaQuery.disableAnimationsOf(context)) _move.forward(from: 0);
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moving = !_move.isCompleted;
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (i, page) in widget.children.indexed)
          _place(
            i,
            active: i == widget.currentIndex,
            moving: moving,
            page: page,
          ),
      ],
    );
  }

  /// Hidden pages are not painted, not hit-tested, hidden from screen
  /// readers and have their animations paused.
  Widget _place(
    int i, {
    required bool active,
    required bool moving,
    required Widget page,
  }) {
    final visible = active || (moving && i == _from);
    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: visible,
        child: IgnorePointer(
          ignoring: !active,
          child: ExcludeSemantics(
            excluding: !active,
            child: FadeTransition(
              opacity: active ? _entering : _leaving,
              child: ScaleTransition(
                scale: active ? _growing : kAlwaysCompleteAnimation,
                child: RepaintBoundary(child: page),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
