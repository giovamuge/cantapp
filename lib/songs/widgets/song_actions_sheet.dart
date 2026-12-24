import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/categories/categories.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/setlist/setlist.dart';
import 'package:cantapp/share/share.dart';
import 'package:cantapp/song/song.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Long-press menu shared by every song list.
Future<void> showSongActions(BuildContext context, SongSummary song) =>
    showAppSheet<void>(
      context,
      title: song.title,
      builder: (_) => BlocProvider(
        create: (context) => SongCubit(
          libraryRepository: context.read<LibraryRepository>(),
          songId: song.id,
        ),
        child: _SongActions(
          song: song,
          onAddToSetlist: () => showSetlistPicker(context, songId: song.id),
          onCategories: () => showCategoryPicker(context, songId: song.id),
        ),
      ),
    );

class _SongActions extends StatelessWidget {
  const new({
    required this.song,
    required this.onAddToSetlist,
    required this.onCategories,
  });

  final SongSummary song;

  /// These go on over the list, once this sheet is closed.
  final VoidCallback onAddToSetlist;
  final VoidCallback onCategories;

  Future<void> _delete(BuildContext context) async {
    final cubit = context.read<SongCubit>();
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteQuestion(song.title),
      message: context.l10n.songDeleteMessage,
    );
    if (confirmed) await cubit.delete();
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void close() => Navigator.pop(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        spacing: 16,
        children: [
          CardGroup(
            children: [
              _Action(
                icon: song.favorite
                    ? CupertinoIcons.star_slash
                    : CupertinoIcons.star,
                label: song.favorite
                    ? l10n.songRemoveFavorite
                    : l10n.songAddFavorite,
                onTap: () {
                  unawaited(HapticFeedback.lightImpact());
                  unawaited(context.read<SongCubit>().toggleFavorite());
                  close();
                },
              ),
              _Action(
                icon: CupertinoIcons.text_badge_plus,
                label: l10n.songAddToSetlist,
                onTap: () {
                  close();
                  onAddToSetlist();
                },
              ),
              _Action(
                icon: CupertinoIcons.tag,
                label: l10n.categories,
                onTap: () {
                  close();
                  onCategories();
                },
              ),
              _Action(
                icon: CupertinoIcons.share,
                label: l10n.share,
                onTap: () {
                  unawaited(
                    context.read<ShareCubit>().shareSongs(
                      name: song.title,
                      songIds: [song.id],
                    ),
                  );
                  close();
                },
              ),
            ],
          ),
          CardGroup(
            children: [
              _Action(
                icon: CupertinoIcons.trash,
                label: l10n.songDelete,
                color: Theme.of(context).colorScheme.error,
                onTap: () => _delete(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => Pressable(
    scale: 0.98,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        spacing: 16,
        children: [
          Icon(icon, size: 21, color: color ?? context.colors.text),
          Expanded(
            child: Text(label, style: AppText.body.copyWith(color: color)),
          ),
        ],
      ),
    ),
  );
}
