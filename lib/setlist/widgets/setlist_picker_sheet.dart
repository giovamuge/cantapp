import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/setlist/cubit/setlist_picker_cubit.dart';
import 'package:cantapp/setlist/widgets/setlist_tile.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user pick, or create, the setlist a song goes to.
Future<void> showSetlistPicker(
  BuildContext context, {
  required int songId,
}) async {
  final added = await showAppSheet<bool>(
    context,
    title: context.l10n.songAddToSetlist,
    builder: (_) => BlocProvider(
      create: (context) => SetlistPickerCubit(
        libraryRepository: context.read<LibraryRepository>(),
        songId: songId,
      ),
      child: const _SetlistPicker(),
    ),
  );
  if (added == null || !context.mounted) return;
  showMessage(
    context,
    added ? context.l10n.songAddedToSetlist : context.l10n.genericErrorTitle,
  );
}

class _SetlistPicker extends StatelessWidget {
  const new();

  Future<void> _addToNew(BuildContext context) async {
    final cubit = context.read<SetlistPickerCubit>();
    final name = await promptText(
      context,
      title: context.l10n.setlistsNewTitle,
      hint: context.l10n.setlistsNewHint,
    );
    if (name != null) await cubit.addToNew(name);
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<SetlistPickerCubit, SetlistPickerState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) =>
            Navigator.pop(context, state.status == SetlistPickerStatus.added),
        builder: (context, state) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            spacing: 16,
            children: [
              if (state.setlists.isNotEmpty)
                DecoratedBox(
                  decoration: cardDecoration(context),
                  child: Column(
                    children: [
                      for (final (i, setlist) in state.setlists.indexed) ...[
                        if (i > 0) const Hairline(indent: 16),
                        SetlistTile(
                          setlist: setlist,
                          icon: CupertinoIcons.add,
                          onTap: () => context.read<SetlistPickerCubit>().addTo(
                            setlist.id,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              MainButton(
                label: context.l10n.setlistsNewTitle,
                onTap: () => _addToNew(context),
              ),
            ],
          ),
        ),
      );
}
