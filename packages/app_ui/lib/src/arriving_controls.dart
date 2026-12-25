import 'package:app_ui/src/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the page has finished arriving: its controls come in only then.
class PageSettled extends InheritedWidget {
  const new({super.key, required this.settled, required super.child});
  final bool settled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PageSettled>()?.settled ??
      true;

  @override
  bool updateShouldNotify(PageSettled old) => old.settled != settled;
}

/// Floating controls that enter from outside the page once it is settled,
/// and leave as soon as it goes.
class ArrivingControls extends StatelessWidget {
  const new({super.key, required this.fromTop, required this.child});
  final bool fromTop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final settled = PageSettled.of(context);
    final duration = Motion.of(
      context,
      Duration(milliseconds: settled ? 420 : 180),
    );
    return AnimatedSlide(
      offset: settled ? Offset.zero : Offset(0, fromTop ? -1.8 : 1.8),
      duration: duration,
      curve: settled ? Curves.easeOutBack : Motion.exit,
      child: AnimatedOpacity(
        opacity: settled ? 1 : 0,
        duration: duration,
        curve: settled ? Motion.enter : Motion.exit,
        child: child,
      ),
    );
  }
}
