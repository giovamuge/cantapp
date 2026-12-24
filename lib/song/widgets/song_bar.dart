import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/categories/categories.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/setlist/setlist.dart';
import 'package:cantapp/share/share.dart';
import 'package:cantapp/song/cubit/song_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Back, an optional title and the song's menu; shared with the setlist
/// player.
class SongBar extends StatelessWidget {
  const new({this.title, super.key});

  final Widget? title;

  @override
  Widget build(BuildContext context) {
    final song = context.select<SongCubit, Song?>((cubit) => cubit.state.song);
    final showsScore = context.select<SongCubit, bool>(
      (cubit) => cubit.state.showsScore,
    );
    return BlocListener<SongCubit, SongState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == SongStatus.deleted,
      listener: (context, _) => context.pop(),
      child: NavigationToolbar(
        leading: Align(
          widthFactor: 1,
          child: GlassButton(
            icon: CupertinoIcons.chevron_back,
            label: context.l10n.back,
            onTap: () => Navigator.maybePop(context),
          ),
        ),
        middle: title,
        trailing: GlassMenuButton(
          actions: song == null
              ? const []
              : _actions(context, song, showsScore: showsScore),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Song song) async {
    final cubit = context.read<SongCubit>();
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteQuestion(song.title),
      message: context.l10n.songDeleteMessage,
    );
    if (confirmed) await cubit.delete();
  }

  List<MenuAction> _actions(
    BuildContext context,
    Song song, {
    required bool showsScore,
  }) {
    final l10n = context.l10n;
    return [
      MenuAction(
        song.favorite ? l10n.songRemoveFavorite : l10n.songAddFavorite,
        song.favorite ? CupertinoIcons.star_slash : CupertinoIcons.star,
        () {
          unawaited(HapticFeedback.lightImpact());
          unawaited(context.read<SongCubit>().toggleFavorite());
        },
      ),
      MenuAction(
        l10n.songAddToSetlist,
        CupertinoIcons.text_badge_plus,
        () => showSetlistPicker(context, songId: song.id),
      ),
      MenuAction(
        l10n.categories,
        CupertinoIcons.tag,
        () => showCategoryPicker(context, songId: song.id),
      ),
      if (song.score.isNotEmpty)
        MenuAction(
          showsScore ? l10n.songShowWords : l10n.songShowScore,
          showsScore
              ? CupertinoIcons.text_alignleft
              : CupertinoIcons.music_note,
          context.read<SongCubit>().toggleScore,
        ),
      MenuAction(
        l10n.songEdit,
        CupertinoIcons.pencil,
        () => context.push('/song/${song.id}/edit'),
      ),
      if (song.originalKind case final kind?)
        MenuAction(
          kind == SourceKind.pdf
              ? l10n.songOriginalPage
              : l10n.songOriginalImage,
          CupertinoIcons.doc_text,
          () => context.push(
            '/source/${song.songbookId}?page=${song.pageStart ?? 1}',
          ),
        ),
      MenuAction(
        l10n.share,
        CupertinoIcons.share,
        () => context.read<ShareCubit>().shareSongs(
          name: song.title,
          songIds: [song.id],
        ),
      ),
      MenuAction(
        l10n.delete,
        CupertinoIcons.trash,
        () => _delete(context, song),
        destructive: true,
      ),
    ];
  }
}
