import 'package:app_ui/app_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';

/// A category on a card: a mark when it is chosen, then what can be done.
class CategoryRow extends StatelessWidget {
  const new({
    required this.name,
    required this.chosen,
    required this.onTap,
    this.count,
    this.actions = const [],
    super.key,
  });

  final String name;
  final bool chosen;
  final VoidCallback onTap;
  final int? count;
  final List<MenuAction> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Expanded(
          child: Pressable(
            scale: 0.98,
            selected: chosen,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body,
                    ),
                  ),
                  if (chosen)
                    Icon(CupertinoIcons.checkmark, size: 20, color: c.accent),
                  if (count case final count?)
                    Text(
                      '$count',
                      style: AppText.callout.copyWith(
                        color: c.secondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (actions.isNotEmpty) RowMenuButton(actions: actions),
      ],
    );
  }
}
