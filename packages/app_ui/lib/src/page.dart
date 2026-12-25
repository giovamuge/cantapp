import 'package:app_ui/src/arriving_controls.dart';
import 'package:app_ui/src/glass.dart';
import 'package:app_ui/src/motion.dart';
import 'package:app_ui/src/space.dart';
import 'package:app_ui/src/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

/// Height of the floating buttons row at the top of a page, below the status
/// bar.
const pageBarHeight = 54.0;

/// Content that scrolls under floating controls dissolves into the paper. Only
/// paint, the same at rest and while pages change: a blur would have to go
/// away then, and be seen to come back.
class EdgeFade extends StatelessWidget {
  const new({super.key, required this.height, this.bottom = false});
  final double height;
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    final page = context.colors.page;
    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: bottom ? Alignment.bottomCenter : Alignment.topCenter,
              end: bottom ? Alignment.topCenter : Alignment.bottomCenter,
              colors: [
                for (final a
                    in bottom
                        ? const [1.0, 0.92, 0.62, 0.20, 0.0]
                        // The small title is read on it.
                        : const [1.0, 0.98, 0.93, 0.55, 0.0])
                  page.withValues(alpha: a),
              ],
              stops: const [0, 0.35, 0.65, 0.86, 1],
            ),
          ),
        ),
      ),
    );
  }
}

/// A page with a large title that scrolls away and leaves a small one in the
/// middle of the bar, between floating glass buttons.
class LargeTitlePage extends StatefulWidget {
  const new({
    super.key,
    required this.title,
    required this.slivers,
    this.showBack = false,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.header,
    this.titleHeight = 44,
    this.sideMargin = Space.page,
    this.titleGap = Space.xl,
    this.overlay,
    this.pageKey,
  });

  final String title;
  final List<Widget> slivers;
  final bool showBack;

  /// On the left, where a page without a way back has room.
  final Widget? leading;
  final List<Widget> actions;

  /// Floating controls at the bottom, above the safe area and the keyboard.
  final Widget? bottom;

  /// Takes the place of the large title.
  final Widget? header;

  /// How far the page scrolls before the title is gone and the small one
  /// appears.
  final double titleHeight;
  final double sideMargin;

  /// Between the title and the content. Less for rows, which bring their own
  /// space, and for what belongs to the title.
  final double titleGap;

  /// Painted over the content and under the floating controls.
  final Widget? overlay;

  /// Names the page without its controls, to turn it as a sheet.
  final GlobalKey? pageKey;

  @override
  State<LargeTitlePage> createState() => _LargeTitlePageState();
}

class _LargeTitlePageState extends State<LargeTitlePage> {
  final ValueNotifier<bool> _collapsed = ValueNotifier(false);

  @override
  void dispose() {
    _collapsed.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      _collapsed.value = n.metrics.pixels > widget.titleHeight;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final top = padding.top + pageBarHeight;
    return Scaffold(
      body: Stack(
        children: [
          RepaintBoundary(
            key: widget.pageKey,
            child: ColoredBox(
              color: context.colors.page,
              child: Stack(
                children: [
                  NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            widget.sideMargin,
                            top + Space.s,
                            widget.sideMargin,
                            widget.titleGap,
                          ),
                          sliver: SliverToBoxAdapter(
                            child:
                                widget.header ??
                                Semantics(
                                  header: true,
                                  child: AnimatedSwitcher(
                                    duration: Motion.of(context, Motion.medium),
                                    layoutBuilder: (current, previous) => Stack(
                                      alignment: Alignment.topLeft,
                                      children: [...previous, ?current],
                                    ),
                                    child: Text(
                                      widget.title,
                                      key: ValueKey(widget.title),
                                      style: AppText.largeTitle,
                                    ),
                                  ),
                                ),
                          ),
                        ),
                        ...widget.slivers,
                        SliverPadding(
                          padding: EdgeInsets.only(
                            bottom:
                                padding.bottom +
                                (widget.bottom == null ? 24 : 88),
                          ),
                        ),
                      ],
                    ),
                  ),
                  EdgeFade(height: top + 10),
                  if (widget.bottom != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: EdgeFade(
                        height: padding.bottom + 90,
                        bottom: true,
                      ),
                    ),
                  if (widget.overlay != null)
                    Positioned.fill(child: widget.overlay!),
                ],
              ),
            ),
          ),
          PageTop(
            child: ArrivingControls(
              fromTop: true,
              child: PageBar(
                title: widget.title,
                collapsed: _collapsed,
                showBack: widget.showBack,
                leading: widget.leading,
                actions: widget.actions,
              ),
            ),
          ),
          if (widget.bottom != null)
            PageBottom(
              child: ArrivingControls(fromTop: false, child: widget.bottom!),
            ),
        ],
      ),
    );
  }
}

/// Floating row: back on the left, the small title once the large one is
/// gone, actions on the right.
class PageBar extends StatelessWidget {
  const new({
    super.key,
    required this.title,
    required this.collapsed,
    this.showBack = false,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final ValueListenable<bool> collapsed;
  final bool showBack;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => NavigationToolbar(
    leading: showBack
        ? Align(
            widthFactor: 1,
            child: GlassButton(
              icon: CupertinoIcons.chevron_back,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              onTap: () => Navigator.maybePop(context),
            ),
          )
        : leading == null
        ? null
        : Align(widthFactor: 1, child: leading),
    middle: ValueListenableBuilder(
      valueListenable: collapsed,
      builder: (context, visible, child) => AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: Motion.of(context, Motion.short),
        child: child,
      ),
      child: ExcludeSemantics(
        child: Text(
          title,
          style: AppText.headline,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: actions,
    ),
  );
}

/// The place of the [PageBar].
class PageTop extends StatelessWidget {
  const new({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    top: MediaQuery.paddingOf(context).top,
    left: 16,
    right: 16,
    height: pageBarHeight,
    child: child,
  );
}

/// The place of the floating controls at the bottom of a page.
class PageBottom extends StatelessWidget {
  const new({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context).bottom;
    return Positioned(
      left: 20,
      right: 20,
      bottom: safe == 0 ? 16 : safe,
      child: child,
    );
  }
}
