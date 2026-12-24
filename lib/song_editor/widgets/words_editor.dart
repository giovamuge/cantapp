import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/song_editor/cubit/song_editor_cubit.dart';
import 'package:cantapp/song_editor/widgets/chord_text.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Title, author and words, to be typed or pasted.
class WordsEditor extends StatelessWidget {
  const new({
    required this.title,
    required this.artist,
    required this.body,
    super.key,
  });

  final TextEditingController title;
  final TextEditingController artist;
  final TextEditingController body;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      children: [
        CardGroup(
          children: [
            _Field(
              controller: title,
              hint: l10n.editorTitleField,
              style: AppText.headline,
            ),
            _Field(controller: artist, hint: l10n.editorArtistField),
            if (context.read<SongEditorCubit>().songId == null)
              const _SongbookRow(),
          ],
        ),
        const SizedBox(height: 16),
        CardGroup(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextField(
                controller: body,
                minLines: 10,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [PastedChordsFormatter()],
                style: AppText.body.copyWith(height: 1.5),
                decoration: InputDecoration.collapsed(
                  hintText: l10n.editorBodyField,
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            l10n.editorHelp,
            style: AppText.caption.copyWith(color: context.colors.secondary),
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const new({
    required this.controller,
    required this.hint,
    this.style = AppText.body,
  });

  final TextEditingController controller;
  final String hint;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    heightFactor: 1,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        style: style,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration.collapsed(hintText: hint),
      ),
    ),
  );
}

/// The songbook a new song goes to.
class _SongbookRow extends StatelessWidget {
  const new();

  Future<void> _choose(BuildContext context, SongEditorState state) async {
    final cubit = context.read<SongEditorCubit>();
    final l10n = context.l10n;
    final chosen = await showAppSheet<({int? id})>(
      context,
      title: l10n.editorSongbook,
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: CardGroup(
          children: [
            for (final (:id, :title) in [
              (id: null, title: l10n.songWithoutSongbook),
              for (final Songbook(:id, :title) in state.songbooks)
                (id: id, title: title),
            ])
              Pressable(
                scale: 0.98,
                selected: id == state.songbookId,
                onTap: () => Navigator.pop(context, (id: id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(child: Text(title, style: AppText.body)),
                      if (id == state.songbookId)
                        Icon(
                          CupertinoIcons.checkmark,
                          size: 20,
                          color: context.colors.accent,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (chosen != null) cubit.chooseSongbook(chosen.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SongEditorCubit>().state;
    final secondary = context.colors.secondary;
    final title = state.songbooks
        .where((songbook) => songbook.id == state.songbookId)
        .firstOrNull
        ?.title;
    return Pressable(
      scale: 0.98,
      onTap: () => _choose(context, state),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          spacing: 12,
          children: [
            Text(context.l10n.editorSongbook, style: AppText.body),
            Expanded(
              child: Text(
                title ?? context.l10n.songWithoutSongbook,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body.copyWith(color: secondary),
              ),
            ),
            Icon(CupertinoIcons.chevron_forward, size: 16, color: secondary),
          ],
        ),
      ),
    );
  }
}
