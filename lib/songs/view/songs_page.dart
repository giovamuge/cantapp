import 'package:app_ui/app_ui.dart';
import 'package:cantapp/categories/categories.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/import/import.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songs/bloc/songs_bloc.dart';
import 'package:cantapp/songs/widgets/widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// All the songs, or only the favorites.
class SongsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        SongsBloc(libraryRepository: context.read<LibraryRepository>())
          ..add(const SongsSubscriptionRequested()),
    child: const SongsView(),
  );
}

class SongsView extends StatelessWidget {
  @visibleForTesting
  const new({super.key});

  Future<void> _chooseCategory(BuildContext context, Category? current) async {
    final bloc = context.read<SongsBloc>();
    final chosen = await showCategoryFilter(context, current: current);
    if (chosen != null) bloc.add(SongsCategoryChanged(chosen.category));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SongsBloc>();
    final (favorites, category, libraryIsEmpty) = context
        .select<SongsBloc, (bool, Category?, bool)>(
          (bloc) => (
            bloc.state.favoritesOnly,
            bloc.state.category,
            bloc.state.libraryIsEmpty,
          ),
        );
    return LargeTitlePage(
      // The title says which songs these are: all, or only the favorites.
      title:
          category?.name ?? (favorites ? l10n.songsFavorites : l10n.tabSongs),
      titleGap: Space.l,
      leading: libraryIsEmpty
          ? null
          : GlassButton(
              icon: category == null
                  ? CupertinoIcons.tag
                  : CupertinoIcons.tag_fill,
              label: l10n.categories,
              color: category == null ? null : context.colors.accent,
              onTap: () => _chooseCategory(context, category),
            ),
      actions: [
        if (!libraryIsEmpty)
          Semantics(
            toggled: favorites,
            child: GlassButton(
              icon: favorites ? CupertinoIcons.star_fill : CupertinoIcons.star,
              label: l10n.songsFavorites,
              color: favorites ? context.colors.accent : null,
              onTap: () => bloc.add(const SongsFavoritesFilterToggled()),
            ),
          ),
        GlassButton(
          icon: CupertinoIcons.add,
          label: l10n.songsAdd,
          onTap: () => context.push('/song/new'),
        ),
      ],
      slivers: [
        if (!libraryIsEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            sliver: SliverToBoxAdapter(
              child: SearchButton(
                hint: favorites
                    ? l10n.searchFavoritesHint
                    : l10n.songsSearchHint,
                onTap: () =>
                    context.push(favorites ? '/search?favorites' : '/search'),
              ),
            ),
          ),
        const _SongList(),
      ],
    );
  }
}

/// The only part that follows every change of the songs.
class _SongList extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SongsBloc>().state;
    final titles = state.titles;
    return LoadSliver(
      isLoading: state.status == SongsStatus.loading,
      hasFailed: state.status == SongsStatus.failure,
      sliver: titles.isEmpty
          ? SliverFillRemaining(
              hasScrollBody: false,
              child: _NoSongs(state: state),
            )
          : SliverPrototypeExtentList.builder(
              prototypeItem: SongTile(song: titles.first.first),
              itemCount: titles.length,
              addAutomaticKeepAlives: false,
              // All of them and the favorites are two lists: each comes in.
              itemBuilder: (_, i) => Arrival(
                key: ValueKey((
                  state.favoritesOnly,
                  state.category?.id,
                  titles[i].first.id,
                )),
                index: i,
                child: switch (titles[i]) {
                  [final song] => SongTile(song: song),
                  final versions => VersionsTile(versions: versions),
                },
              ),
            ),
    );
  }
}

/// Why there are no songs, and what to do about it.
class _NoSongs extends StatelessWidget {
  const new({required this.state});

  final SongsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (state.category != null) {
      return EmptyState(
        icon: CupertinoIcons.tag,
        title: l10n.categoryEmptyTitle,
        message: l10n.categoryEmptyMessage,
      );
    }
    if (state.favoritesOnly) {
      return EmptyState(
        icon: CupertinoIcons.star,
        title: l10n.songsNoFavoritesTitle,
        message: l10n.songsNoFavoritesMessage,
      );
    }
    return EmptyState(
      icon: CupertinoIcons.music_note_2,
      title: l10n.songsEmptyTitle,
      message: l10n.songsEmptyMessage,
      action: const ImportButton(),
    );
  }
}
