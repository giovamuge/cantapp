import 'dart:async';
import 'dart:math' as math;

import 'package:app_ui/src/glass.dart';
import 'package:app_ui/src/hairline.dart';
import 'package:app_ui/src/motion.dart';
import 'package:app_ui/src/pressable.dart';
import 'package:app_ui/src/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class MenuAction {
  const new(this.label, this.icon, this.onSelected, {this.destructive = false});
  final String label;
  final IconData icon;
  final VoidCallback onSelected;
  final bool destructive;
}

/// Opens a menu out of the button built by [context], and does what is picked.
Future<void> _open(BuildContext context, List<MenuAction> actions) async {
  final button = context.findRenderObject()! as RenderBox;
  final navigator = Navigator.of(context, rootNavigator: true);
  final screen = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final picked = await navigator.push(
    _MenuRoute(
      actions: actions,
      anchor: button.localToGlobal(Offset.zero, ancestor: screen) & button.size,
      dismissLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      duration: Motion.of(context, const Duration(milliseconds: 280)),
      themes: InheritedTheme.capture(from: context, to: navigator.context),
    ),
  );
  picked?.onSelected();
}

/// Opens the menu of something that was held: [subject], a copy of it, rises
/// from its place [from] while all the rest goes dark, and the menu opens under
/// it. The original is hidden by who calls, until [onClosed]: it comes in the
/// very frame that takes the copy away, or the place would blink.
Future<void> showSubjectMenu(
  BuildContext context, {
  required List<MenuAction> actions,
  required Widget subject,
  required Rect from,
  required double pressedScale,
  required VoidCallback onClosed,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = _SubjectMenuRoute(
    actions: actions,
    anchor: from,
    subject: subject,
    pressedScale: pressedScale,
    dismissLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    duration: Motion.of(context, const Duration(milliseconds: 320)),
    themes: InheritedTheme.capture(from: context, to: navigator.context),
  );
  final result = navigator.push(route);
  route.animation!.addStatusListener((status) {
    if (status.isDismissed) onClosed();
  });
  // Taken away without going back, by a link for example.
  unawaited(route.completed.whenComplete(onClosed));
  final picked = await result;
  picked?.onSelected();
}

/// The round "more" button with its menu.
class GlassMenuButton extends StatelessWidget {
  const new({super.key, required this.actions});
  final List<MenuAction> actions;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) => GlassButton(
      icon: CupertinoIcons.ellipsis,
      label: MaterialLocalizations.of(context).moreButtonTooltip,
      onTap: actions.isEmpty ? null : () => _open(context, actions),
    ),
  );
}

/// The "more" button of a row: only its icon.
class RowMenuButton extends StatelessWidget {
  const new({super.key, required this.actions});
  final List<MenuAction> actions;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) => Pressable(
      label: MaterialLocalizations.of(context).moreButtonTooltip,
      scale: 0.85,
      onTap: () => _open(context, actions),
      child: SizedBox.square(
        dimension: 44,
        child: Icon(
          CupertinoIcons.ellipsis,
          size: 20,
          color: context.colors.secondary,
        ),
      ),
    ),
  );
}

/// The menu grows out of its button and goes back into it.
class _MenuRoute extends PopupRoute<MenuAction> {
  new({
    required this.actions,
    required this.anchor,
    required this.dismissLabel,
    required this.duration,
    required this.themes,
  });

  final List<MenuAction> actions;
  final Rect anchor;
  final String dismissLabel;
  final Duration duration;
  final CapturedThemes themes;

  @override
  Color? get barrierColor => Colors.black.withValues(alpha: 0.12);

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => dismissLabel;

  @override
  Duration get transitionDuration => duration;

  @override
  Duration get reverseTransitionDuration => duration * 0.6;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => themes.wrap(
    CustomSingleChildLayout(
      delegate: _MenuLayout(anchor, MediaQuery.paddingOf(context)),
      child: _Menu(actions: actions),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final size = MediaQuery.sizeOf(context);
    final from = anchor.center;
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.3, end: 1).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutQuint,
            reverseCurve: Curves.easeInCubic,
          ),
        ),
        alignment: Alignment(
          from.dx / size.width * 2 - 1,
          from.dy / size.height * 2 - 1,
        ),
        child: child,
      ),
    );
  }
}

/// The menu of something that rises above a darker screen.
class _SubjectMenuRoute extends _MenuRoute {
  new({
    required super.actions,
    required super.anchor,
    required this.subject,
    required this.pressedScale,
    required super.dismissLabel,
    required super.duration,
    required super.themes,
  });

  final Widget subject;
  final double pressedScale;

  @override
  Color? get barrierColor => Colors.black.withValues(alpha: 0.45);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => themes.wrap(
    Flow(
      delegate: _SubjectMenuFlow(
        animation: animation,
        anchor: anchor,
        safe: MediaQuery.paddingOf(context),
        pressedScale: pressedScale,
      ),
      children: [
        // Touching it closes the menu, as everywhere else.
        IgnorePointer(child: ExcludeSemantics(child: subject)),
        _Menu(actions: actions),
      ],
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

/// Paints the subject and the menu under it. When the menu has no room there,
/// both go up.
class _SubjectMenuFlow extends FlowDelegate {
  new({
    required this.animation,
    required this.anchor,
    required this.safe,
    required this.pressedScale,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Rect anchor;
  final EdgeInsets safe;
  final double pressedScale;

  static const _raised = 1.04;
  static const _gap = 24.0;
  static const _margin = 12.0;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      i == 0
      ? BoxConstraints.tight(anchor.size)
      : BoxConstraints(
          maxWidth: math.min(300, constraints.maxWidth - _margin * 2),
          maxHeight: constraints.maxHeight - safe.vertical - _margin * 2,
        );

  @override
  void paintChildren(FlowPaintingContext context) {
    final menu = context.getChildSize(1)!;
    final closing = animation.status == AnimationStatus.reverse;
    final t = (closing ? Curves.easeInCubic : Curves.easeOutQuint).transform(
      animation.value,
    );
    final first = safe.top + _margin;
    final last = context.size.height - safe.bottom - _margin;
    final lowest = last - menu.height - _gap - anchor.height;
    final top = anchor.top.clamp(first, math.max(first, lowest));
    final up = (top - anchor.top) * t;
    final rest = closing ? 1.0 : pressedScale;
    _paint(
      context,
      0,
      at: anchor.topLeft.translate(0, up),
      around: anchor.size.center(Offset.zero),
      scale: rest + (_raised - rest) * t,
    );

    final onTheLeft = anchor.center.dx <= context.size.width / 2;
    final left = (onTheLeft ? anchor.left : anchor.right - menu.width).clamp(
      _margin,
      context.size.width - _margin - menu.width,
    );
    _paint(
      context,
      1,
      at: Offset(
        left,
        math.min(top + anchor.height + _gap, last - menu.height),
      ),
      around: Offset(onTheLeft ? 0 : menu.width, 0),
      scale: 0.3 + 0.7 * t,
      opacity: (animation.value * 2).clamp(0.0, 1.0),
    );
  }

  void _paint(
    FlowPaintingContext context,
    int child, {
    required Offset at,
    required Offset around,
    required double scale,
    double opacity = 1,
  }) => context.paintChild(
    child,
    opacity: opacity,
    transform: Matrix4.identity()
      ..translateByDouble(at.dx + around.dx, at.dy + around.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-around.dx, -around.dy, 0, 1),
  );

  @override
  bool shouldRelayout(_SubjectMenuFlow old) =>
      old.anchor != anchor || old.safe != safe;

  @override
  bool shouldRepaint(_SubjectMenuFlow old) =>
      old.animation != animation || shouldRelayout(old);
}

/// Below the button, its right edges in line; above when there is no room.
class _MenuLayout extends SingleChildLayoutDelegate {
  const new(this.anchor, this.safe);
  final Rect anchor;
  final EdgeInsets safe;

  static const _gap = 8.0;
  static const _margin = 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: math.min(300, constraints.maxWidth - _margin * 2),
        maxHeight: constraints.maxHeight - safe.vertical - _margin * 2,
      );

  @override
  Offset getPositionForChild(Size size, Size child) {
    final below = anchor.bottom + _gap;
    final lowest = size.height - safe.bottom - _margin - child.height;
    final above = anchor.top - _gap - child.height;
    final top = below <= lowest || above < safe.top
        ? math.min(below, lowest)
        : above;
    return Offset(
      (anchor.right - child.width).clamp(
        _margin,
        size.width - _margin - child.width,
      ),
      math.max(safe.top + _margin, top),
    );
  }

  @override
  bool shouldRelayout(_MenuLayout old) =>
      old.anchor != anchor || old.safe != safe;
}

class _Menu extends StatelessWidget {
  const new({required this.actions});
  final List<MenuAction> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.card,
        shape: RoundedSuperellipseBorder(
          borderRadius: const BorderRadius.all(Radius.circular(26)),
          side: BorderSide(color: c.hairline, width: 0.5),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: DefaultTextStyle(
        style: Theme.of(context).textTheme.bodyLarge!
            .merge(AppText.body)
            .copyWith(color: c.text),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: IntrinsicWidth(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 232),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, action) in actions.indexed) ...[
                    // What cannot be undone stands apart.
                    if (i > 0 &&
                        action.destructive &&
                        !actions[i - 1].destructive)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Hairline(indent: 12),
                      ),
                    _MenuRow(action: action),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatefulWidget {
  const new({required this.action});
  final MenuAction action;

  @override
  State<_MenuRow> createState() => _MenuRowState();
}

class _MenuRowState extends State<_MenuRow> {
  bool _down = false;

  void _set(bool down) => setState(() => _down = down);

  void _pick() {
    unawaited(HapticFeedback.selectionClick());
    Navigator.pop(context, widget.action);
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    final color = action.destructive
        ? Theme.of(context).colorScheme.error
        : context.colors.text;
    return Semantics(
      button: true,
      child: FocusableActionDetector(
        onShowFocusHighlight: _set,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _pick();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _set(true),
          onTapCancel: () => _set(false),
          onTapUp: (_) => _set(false),
          onTap: _pick,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: _down ? context.colors.hairline : null,
              shape: const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(action.icon, size: 20, color: color),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(action.label, style: TextStyle(color: color)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
