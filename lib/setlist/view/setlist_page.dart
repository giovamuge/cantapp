import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/setlist/cubit/setlist_cubit.dart';
import 'package:cantapp/setlist/widgets/widgets.dart';
import 'package:cantapp/share/share.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The songs of a setlist, in order, and where it has got to.
class SetlistPage extends StatelessWidget {
  const new({required this.setlistId, super.key});

  final int setlistId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SetlistCubit(
      libraryRepository: context.read<LibraryRepository>(),
      setlistId: setlistId,
    ),
    child: const SetlistView(),
  );
}

class SetlistView extends StatefulWidget {
  @visibleForTesting
  const new({super.key});

  @override
  State<SetlistView> createState() => _SetlistViewState();
}

class _SetlistViewState extends State<SetlistView> {
  bool _editing = false;

  void _play(int start) => unawaited(
    context.push(
      '/play/${context.read<SetlistCubit>().setlistId}?start=$start',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (name, place, hasSongs) = context
        .select<SetlistCubit, (String, int?, bool)>(
          (cubit) => (
            cubit.state.setlist?.name ?? '',
            cubit.state.place,
            cubit.state.items.isNotEmpty,
          ),
        );
    final editing = _editing && hasSongs;
    return BlocListener<SetlistCubit, SetlistState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == SetlistStatus.deleted,
      listener: (context, _) => context.pop(),
      child: LargeTitlePage(
        title: name,
        showBack: true,
        actions: [
          if (hasSongs)
            GlassTextButton(
              label: editing ? l10n.setlistEditDone : l10n.setlistEdit,
              onTap: () => setState(() => _editing = !editing),
            ),
          if (!editing) const _SetlistMenu(),
        ],
        bottom: !hasSongs
            ? null
            : editing
            ? MainButton(
                icon: CupertinoIcons.add,
                label: l10n.setlistAddSongs,
                onTap: () => showSongPicker(context),
              )
            : MainButton(
                icon: CupertinoIcons.play_fill,
                label: place == null
                    ? l10n.play
                    : l10n.setlistContinue(place + 1),
                onTap: () => _play(place ?? 0),
              ),
        slivers: [_SetlistSongs(editing: editing, onPlay: _play)],
      ),
    );
  }
}

/// The only part that follows every change of the songs.
class _SetlistSongs extends StatelessWidget {
  const new({required this.editing, required this.onPlay});

  final bool editing;
  final ValueChanged<int> onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<SetlistCubit>().state;
    return LoadSliver(
      isLoading: state.status == SetlistStatus.loading,
      hasFailed: state.status == SetlistStatus.failure,
      sliver: state.items.isNotEmpty
          ? _SetlistItems(state: state, editing: editing, onPlay: onPlay)
          : SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: CupertinoIcons.music_note_list,
                title: l10n.setlistEmptyTitle,
                message: l10n.setlistEmptyMessage,
                action: MainButton(
                  label: l10n.setlistAddSongs,
                  onTap: () => showSongPicker(context),
                ),
              ),
            ),
    );
  }
}

class _SetlistItems extends StatelessWidget {
  const new({required this.state, required this.editing, required this.onPlay});

  final SetlistState state;
  final bool editing;
  final ValueChanged<int> onPlay;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SetlistCubit>();
    final items = state.items;
    return SliverCard(
      sliver: SliverReorderableList(
        itemCount: items.length,
        onReorderStart: (_) => HapticFeedback.mediumImpact(),
        onReorderItem: (from, to) {
          unawaited(HapticFeedback.selectionClick());
          unawaited(cubit.reorder(from, to));
        },
        proxyDecorator: (child, _, _) => Material(
          color: context.colors.card,
          elevation: 6,
          shadowColor: Colors.black38,
          borderRadius: BorderRadius.circular(18),
          child: child,
        ),
        itemBuilder: (context, i) => SetlistRow(
          key: ValueKey(items[i].entryId),
          item: items[i],
          index: i,
          isPlace: i == state.place,
          isLast: i == items.length - 1,
          editing: editing,
          onTap: () => onPlay(i),
          onRemove: () => unawaited(cubit.remove(items[i].entryId)),
        ),
      ),
    );
  }
}

class _SetlistMenu extends StatelessWidget {
  const new();

  Future<void> _rename(BuildContext context, Setlist setlist) async {
    final cubit = context.read<SetlistCubit>();
    final name = await promptText(
      context,
      title: context.l10n.setlistRename,
      initial: setlist.name,
    );
    if (name != null) await cubit.rename(name);
  }

  Future<void> _delete(BuildContext context, Setlist setlist) async {
    final cubit = context.read<SetlistCubit>();
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteQuestion(setlist.name),
      message: context.l10n.setlistDeleteMessage,
    );
    if (confirmed) await cubit.delete();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<SetlistCubit>();
    final state = context.watch<SetlistCubit>().state;
    final setlist = state.setlist;
    return GlassMenuButton(
      actions: [
        if (setlist != null) ...[
          if (state.items.any((item) => item.played))
            MenuAction(
              l10n.setlistRestart,
              CupertinoIcons.arrow_counterclockwise,
              () => cubit.moveTo(0),
            ),
          MenuAction(
            l10n.rename,
            CupertinoIcons.pencil,
            () => _rename(context, setlist),
          ),
          if (state.items.isNotEmpty)
            MenuAction(
              l10n.share,
              CupertinoIcons.share,
              () => context.read<ShareCubit>().shareSongs(
                name: setlist.name,
                songIds: [for (final item in state.items) item.song.id],
              ),
            ),
          MenuAction(
            l10n.delete,
            CupertinoIcons.trash,
            () => _delete(context, setlist),
            destructive: true,
          ),
        ],
      ],
    );
  }
}
