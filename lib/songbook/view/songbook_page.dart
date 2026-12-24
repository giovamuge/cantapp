import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songbook/cubit/songbook_cubit.dart';
import 'package:cantapp/songbook/widgets/songbook_actions.dart';
import 'package:cantapp/songbook/widgets/songbook_search_bar.dart';
import 'package:cantapp/songs/songs.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The index of a songbook: number, title, first line and, for songs with
/// chords, a mark.
class SongbookPage extends StatelessWidget {
  const new({required this.songbookId, super.key});

  final int songbookId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SongbookCubit(
      libraryRepository: context.read<LibraryRepository>(),
      songbookId: songbookId,
    ),
    child: const SongbookView(),
  );
}

class SongbookView extends StatefulWidget {
  @visibleForTesting
  const new({super.key});

  @override
  State<SongbookView> createState() => _SongbookViewState();
}

class _SongbookViewState extends State<SongbookView> {
  final GlobalKey<State<StatefulWidget>> _page = GlobalKey();

  /// For controls that are only seen leaving.
  static void _still() {}

  void _openSong(SongSummary song) {
    FocusManager.instance.primaryFocus?.unfocus();
    final searching =
        context.read<SongbookCubit>().state.search != SongbookSearch.off;
    unawaited(
      context.push(
        '/song/${song.id}',
        extra: LeafTurn(
          source: _page,
          departingTop: const Stack(
            children: [
              PageTop(
                child: PageBar(
                  title: '',
                  collapsed: AlwaysStoppedAnimation(false),
                  showBack: true,
                  actions: [
                    GlassButton(
                      icon: CupertinoIcons.ellipsis,
                      label: '',
                      onTap: _still,
                    ),
                  ],
                ),
              ),
            ],
          ),
          departing: searching
              ? null
              : const Stack(
                  children: [
                    PageBottom(child: SongbookSearchButtons(onSearch: null)),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, count, searching, loading) = context
        .select<SongbookCubit, (String, int, bool, bool)>(
          (cubit) => (
            cubit.state.songbook?.title ?? '',
            cubit.state.songs.length,
            cubit.state.search != SongbookSearch.off,
            cubit.state.status == SongbookStatus.loading,
          ),
        );
    return BlocListener<SongbookCubit, SongbookState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == SongbookStatus.deleted,
      listener: (context, _) => context.pop(),
      child: BookPaperTheme(
        child: LargeTitlePage(
          title: title,
          pageKey: _page,
          titleHeight: searching ? 44 : 130,
          sideMargin: SongIndexRow.margin,
          titleGap: Space.m,
          overlay: const BookFold(),
          // The title page makes room for the results while searching.
          header: AnimatedSize(
            duration: Motion.of(context, Motion.medium),
            curve: Motion.enter,
            alignment: Alignment.topCenter,
            child: BookTitlePage(
              title: title,
              songsLabel: loading ? '' : l10n.songCount(count),
              indexTitle: l10n.songbookIndex,
              compact: searching,
            ),
          ),
          showBack: true,
          actions: const [_SongbookMenu()],
          bottom: count == 0 ? null : const SongbookSearchBar(),
          slivers: [_Songs(onOpen: _openSong)],
        ),
      ),
    );
  }
}

/// The only part that follows the search, letter by letter.
class _Songs extends StatelessWidget {
  const new({required this.onOpen});

  final ValueChanged<SongSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SongbookCubit>().state;
    return LoadSliver(
      isLoading: state.status == SongbookStatus.loading,
      hasFailed: state.status == SongbookStatus.failure,
      sliver: _SongIndex(state: state, onOpen: onOpen),
    );
  }
}

class _SongIndex extends StatelessWidget {
  const new({required this.state, required this.onOpen});

  final SongbookState state;
  final ValueChanged<SongSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final songs = state.matching;
    if (songs.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: state.songs.isEmpty
            ? EmptyState(
                icon: CupertinoIcons.music_note,
                title: l10n.songbookEmptyTitle,
                message: l10n.songbookEmptyMessage,
              )
            : EmptyState(
                icon: CupertinoIcons.search,
                title: l10n.noResultsTitle,
                message: l10n.noResultsMessage,
              ),
      );
    }
    return SliverPrototypeExtentList.builder(
      prototypeItem: SongIndexRow(song: songs.first),
      itemCount: songs.length,
      addAutomaticKeepAlives: false,
      itemBuilder: (_, i) => SongIndexRow(
        key: ValueKey(songs[i].id),
        song: songs[i],
        onTap: () => onOpen(songs[i]),
      ),
    );
  }
}

class _SongbookMenu extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final songbook = context.select<SongbookCubit, Songbook?>(
      (cubit) => cubit.state.songbook,
    );
    final cubit = context.read<SongbookCubit>();
    return GlassMenuButton(
      actions: songbook == null
          ? const []
          : songbookActions(
              context,
              songbook,
              onRename: cubit.rename,
              onDelete: cubit.delete,
            ),
    );
  }
}
