import 'package:app_ui/src/glass.dart';
import 'package:app_ui/src/hairline.dart';
import 'package:app_ui/src/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

/// A half-height sheet with a centered title and a round close button. The
/// screen behind stays visible, only slightly dimmed.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  IconData closeIcon = CupertinoIcons.xmark,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true, // Above the tab bar.
  isScrollControlled: true,
  useSafeArea: true, // A long one stops under the status bar.
  barrierColor: Colors.black.withValues(alpha: 0.12),
  constraints: const BoxConstraints(maxWidth: 560),
  builder: (context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppSheetBar(title: title, closeIcon: closeIcon),
      Flexible(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + 16,
          ),
          child: builder(context),
        ),
      ),
    ],
  ),
);

/// The top of a sheet: its title and the button that closes it.
class AppSheetBar extends StatelessWidget {
  const new({
    super.key,
    required this.title,
    this.closeIcon = CupertinoIcons.xmark,
  });

  final String title;
  final IconData closeIcon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
    child: SizedBox(
      height: GlassButton.size,
      child: NavigationToolbar(
        middle: Semantics(
          header: true,
          child: Text(title, style: AppText.headline),
        ),
        trailing: GlassButton(
          icon: closeIcon,
          label: MaterialLocalizations.of(context).closeButtonTooltip,
          onTap: () => Navigator.pop(context),
        ),
      ),
    ),
  );
}

/// The card that groups rows on a page or a sheet.
Decoration cardDecoration(BuildContext context) => ShapeDecoration(
  color: context.colors.card,
  shape: const RoundedSuperellipseBorder(
    borderRadius: BorderRadius.all(Radius.circular(26)),
  ),
);

/// The card of a [CardGroup] around a list built as it scrolls.
class SliverCard extends StatelessWidget {
  const new({super.key, required this.sliver});
  final Widget sliver;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    sliver: DecoratedSliver(
      decoration: cardDecoration(context),
      sliver: sliver,
    ),
  );
}

/// Rows grouped on a card, separated by hairlines.
class CardGroup extends StatelessWidget {
  const new({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: cardDecoration(context),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Hairline(indent: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: child,
            ),
          ),
        ],
      ],
    ),
  );
}
