import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songs/widgets/song_actions_sheet.dart';
import 'package:cantapp/songs/widgets/song_tile.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The songs with one title: where each is from and how it starts, that two
/// different songs are not taken for the same.
Future<void> showVersions(BuildContext context, List<SongSummary> versions) =>
    showAppSheet<void>(
      context,
      title: versions.first.title,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: CardGroup(
          children: [
            for (final song in versions)
              _Version(
                song: song,
                onTap: () {
                  Navigator.pop(sheet);
                  unawaited(context.push('/song/${song.id}'));
                },
                onLongPress: () {
                  Navigator.pop(sheet);
                  unawaited(showSongActions(context, song));
                },
              ),
          ],
        ),
      ),
    );

class _Version extends StatelessWidget {
  const new({
    required this.song,
    required this.onTap,
    required this.onLongPress,
  });

  final SongSummary song;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final opening = [
      if (song.hasScore) context.l10n.songScore,
      ?song.firstLine,
    ].join(', ');
    return Pressable(
      scale: 0.98,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  songOrigin(context, song),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body,
                ),
                if (opening.isNotEmpty)
                  Text(
                    opening,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.callout.copyWith(
                      color: context.colors.secondary,
                    ),
                  ),
              ],
            ),
          ),
          SongMarks(favorite: song.favorite, hasChords: song.hasChords),
        ],
      ),
    );
  }
}
