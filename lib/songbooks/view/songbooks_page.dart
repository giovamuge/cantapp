import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/import/import.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songbooks/cubit/songbooks_cubit.dart';
import 'package:cantapp/songbooks/widgets/book_shelf.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The songbooks as notebooks on a shelf.
class SongbooksPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        SongbooksCubit(libraryRepository: context.read<LibraryRepository>()),
    child: const SongbooksView(),
  );
}

class SongbooksView extends StatelessWidget {
  @visibleForTesting
  const new({super.key});

  @override
  Widget build(BuildContext context) => LargeTitlePage(
    title: context.l10n.tabSongbooks,
    actions: [
      GlassButton(
        icon: CupertinoIcons.add,
        label: context.l10n.songbooksImport,
        color: Theme.of(context).colorScheme.primary,
        onTap: () => context.push('/import'),
      ),
    ],
    slivers: const [_Books()],
  );
}

/// The only part that follows the library.
class _Books extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SongbooksCubit>().state;
    return LoadSliver(
      isLoading: state.status == SongbooksStatus.loading,
      hasFailed: state.status == SongbooksStatus.failure,
      sliver: BookShelf(
        books: state.songbooks,
        empty: SliverFillRemaining(
          hasScrollBody: false,
          child: Arrival(
            child: EmptyState(
              icon: CupertinoIcons.book,
              title: context.l10n.songbooksEmptyTitle,
              message: context.l10n.songbooksEmptyMessage,
              action: const ImportButton(),
            ),
          ),
        ),
      ),
    );
  }
}
