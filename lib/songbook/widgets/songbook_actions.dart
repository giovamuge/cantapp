import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/share/share.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';

/// What can be done with a songbook, from its page and from the shelf.
List<MenuAction> songbookActions(
  BuildContext context,
  Songbook songbook, {
  required ValueChanged<String> onRename,
  required VoidCallback onDelete,
}) {
  final l10n = context.l10n;
  return [
    MenuAction(
      l10n.songsAdd,
      CupertinoIcons.add,
      () => context.push('/song/new?book=${songbook.id}'),
    ),
    if (songbook.hasOriginal)
      MenuAction(
        l10n.songbookOriginal,
        CupertinoIcons.doc_text,
        () => context.push('/source/${songbook.id}'),
      ),
    MenuAction(l10n.rename, CupertinoIcons.pencil, () async {
      final title = await promptText(
        context,
        title: l10n.songbookRename,
        initial: songbook.title,
      );
      if (title != null) onRename(title);
    }),
    MenuAction(
      l10n.share,
      CupertinoIcons.share,
      () => context.read<ShareCubit>().shareSongbook(songbook),
    ),
    MenuAction(l10n.delete, CupertinoIcons.trash, () async {
      final confirmed = await confirmAction(
        context,
        title: l10n.deleteQuestion(songbook.title),
        message: l10n.songbookDeleteMessage,
      );
      if (confirmed) onDelete();
    }, destructive: true),
  ];
}
