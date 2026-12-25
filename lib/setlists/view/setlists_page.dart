import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/setlist/setlist.dart';
import 'package:cantapp/setlists/cubit/setlists_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// All the setlists, the most recent first.
class SetlistsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        SetlistsCubit(libraryRepository: context.read<LibraryRepository>()),
    child: const SetlistsView(),
  );
}

class SetlistsView extends StatelessWidget {
  @visibleForTesting
  const new({super.key});

  static Future<void> _create(BuildContext context) async {
    final cubit = context.read<SetlistsCubit>();
    final name = await promptText(
      context,
      title: context.l10n.setlistsNewTitle,
      hint: context.l10n.setlistsNewHint,
      confirm: context.l10n.setlistsCreate,
    );
    if (name != null) await cubit.create(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<SetlistsCubit, SetlistsState>(
      listenWhen: (previous, current) =>
          previous.createdId != current.createdId,
      listener: (context, state) => context.go('/setlists/${state.createdId}'),
      child: LargeTitlePage(
        title: l10n.tabSetlists,
        actions: [
          GlassButton(
            icon: CupertinoIcons.add,
            label: l10n.setlistsNewTitle,
            color: context.colors.accent,
            onTap: () => _create(context),
          ),
        ],
        slivers: const [_Setlists()],
      ),
    );
  }
}

/// The only part that follows the library.
class _Setlists extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<SetlistsCubit>().state;
    return LoadSliver(
      isLoading: state.status == SetlistsStatus.loading,
      hasFailed: state.status == SetlistsStatus.failure,
      sliver: state.setlists.isEmpty
          ? SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: CupertinoIcons.list_number,
                title: l10n.setlistsEmptyTitle,
                message: l10n.setlistsEmptyMessage,
                action: MainButton(
                  label: l10n.setlistsNewTitle,
                  onTap: () => SetlistsView._create(context),
                ),
              ),
            )
          : SliverCard(
              sliver: SliverList.separated(
                itemCount: state.setlists.length,
                separatorBuilder: (_, _) => const Hairline(indent: Space.l),
                itemBuilder: (context, i) => SetlistTile(
                  key: ValueKey(state.setlists[i].id),
                  setlist: state.setlists[i],
                  onTap: () => context.go('/setlists/${state.setlists[i].id}'),
                ),
              ),
            ),
    );
  }
}
