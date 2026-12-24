import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/search/bloc/search_bloc.dart';
import 'package:cantapp/songs/songs.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Looks for a song by its title, its words or its number.
class SearchPage extends StatelessWidget {
  const new({this.favoritesOnly = false, super.key});

  final bool favoritesOnly;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SearchBloc(
      libraryRepository: context.read<LibraryRepository>(),
      favoritesOnly: favoritesOnly,
    ),
    child: const SearchView(),
  );
}

class SearchView extends StatelessWidget {
  @visibleForTesting
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SearchBloc>();
    final top = MediaQuery.paddingOf(context).top + pageBarHeight;
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(padding: EdgeInsets.only(top: top + 12)),
              const _Results(),
              SliverPadding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom + 24,
                ),
              ),
            ],
          ),
          EdgeFade(height: top + 10),
          PageTop(
            child: Row(
              children: [
                Expanded(
                  child: AppSearchField(
                    autofocus: true,
                    flies: true,
                    hint: bloc.favoritesOnly
                        ? l10n.searchFavoritesHint
                        : l10n.songsSearchHint,
                    clearLabel: l10n.songsSearchClear,
                    onChanged: (query) => bloc.add(SearchQueryChanged(query)),
                  ),
                ),
                const SizedBox(width: 12),
                GlassButton(
                  icon: CupertinoIcons.xmark,
                  label: l10n.songbookSearchClose,
                  onTap: () => Navigator.maybePop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final SearchState(:status, :songs) = context.watch<SearchBloc>().state;
    if (songs.isNotEmpty) {
      return SliverList.builder(
        itemCount: songs.length,
        addAutomaticKeepAlives: false,
        // Songs that stay while the words change are moved, not made again.
        findChildIndexCallback: (key) {
          final id = (key as ValueKey<int>).value;
          final index = songs.indexWhere((song) => song.id == id);
          return index < 0 ? null : index;
        },
        itemBuilder: (context, i) => Arrival(
          key: ValueKey(songs[i].id),
          index: i,
          child: SongTile(
            song: songs[i],
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              unawaited(context.push('/song/${songs[i].id}'));
            },
          ),
        ),
      );
    }
    final message = switch (status) {
      SearchStatus.initial => EmptyState(
        icon: CupertinoIcons.text_quote,
        title: l10n.searchStartTitle,
        message: l10n.searchStartMessage,
      ),
      // It takes less than it would to notice a spinner.
      SearchStatus.searching => const SizedBox(),
      SearchStatus.success => EmptyState(
        icon: CupertinoIcons.search,
        title: l10n.noResultsTitle,
        message: l10n.noResultsMessage,
      ),
      SearchStatus.failure => const ErrorView(),
    };
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Arrival(key: ValueKey(status), child: message),
    );
  }
}
