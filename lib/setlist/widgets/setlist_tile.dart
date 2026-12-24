import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// A setlist among the others: its name and how many songs it has.
class SetlistTile extends StatelessWidget {
  const new({
    required this.setlist,
    required this.onTap,
    this.icon = CupertinoIcons.chevron_forward,
    super.key,
  });

  final Setlist setlist;
  final VoidCallback onTap;

  /// What a tap does: opens it, unless said otherwise.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final secondary = context.colors.secondary;
    return Pressable(
      scale: 0.98,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    setlist.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.headline,
                  ),
                  Text(
                    context.l10n.songCount(setlist.songCount),
                    style: AppText.callout.copyWith(color: secondary),
                  ),
                ],
              ),
            ),
            Icon(icon, size: 18, color: secondary),
          ],
        ),
      ),
    );
  }
}
