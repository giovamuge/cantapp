import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songs/widgets/chords_mark.dart';
import 'package:cantapp/songs/widgets/song_actions_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// A row of a songbook's index.
class SongIndexRow extends StatelessWidget {
  const new({super.key, required this.song, this.onTap});

  final SongSummary song;
  final VoidCallback? onTap;

  /// Clear of the fold and of the page edges.
  static const margin = 28.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      scale: 0.98,
      onTap: onTap ?? () => context.push('/song/${song.id}'),
      onLongPress: () => showSongActions(context, song),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: margin, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  flex: 0,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.6,
                    ),
                    child: Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
                if (song.hasChords) ...[
                  const SizedBox(width: 8),
                  const ChordsMark(),
                ],
                if (song.favorite) ...[
                  const SizedBox(width: 8),
                  Icon(
                    CupertinoIcons.star_fill,
                    size: 14,
                    color: c.accent,
                    semanticLabel: context.l10n.songFavorite,
                  ),
                ],
                const SizedBox(width: 8),
                Expanded(
                  child: song.number == null
                      ? const SizedBox()
                      : const IndexLeader(),
                ),
                if (song.number != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    song.number!,
                    maxLines: 1,
                    style: AppText.headline.copyWith(
                      color: c.accent,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            // Kept when empty: every row has the same height.
            Padding(
              padding: const EdgeInsets.only(right: 48),
              child: Text(
                song.firstLine ?? song.artist ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.callout.copyWith(color: c.secondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
