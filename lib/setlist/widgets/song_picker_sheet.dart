import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/setlist/cubit/setlist_cubit.dart';
import 'package:cantapp/songs/songs.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Searchable list to append songs to the setlist of [context]; it stays open
/// for more than one.
Future<void> showSongPicker(BuildContext context) {
  final setlist = context.read<SetlistCubit>();
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: setlist),
        BlocProvider(
          create: (context) =>
              SongsBloc(libraryRepository: context.read<LibraryRepository>())
                ..add(const SongsSubscriptionRequested()),
        ),
      ],
      child: const _SongPicker(),
    ),
  );
}

class _SongPicker extends StatefulWidget {
  const new();

  @override
  State<_SongPicker> createState() => _SongPickerState();
}

class _SongPickerState extends State<_SongPicker> {
  /// Marked in this visit: a song can also be there from before.
  final _added = <int>{};

  void _add(int songId) {
    unawaited(context.read<SetlistCubit>().addSong(songId));
    unawaited(HapticFeedback.lightImpact());
    setState(() => _added.add(songId));
  }

  @override
  Widget build(BuildContext context) {
    final songs = context.select<SongsBloc, List<SongSummary>>(
      (bloc) => bloc.state.songs,
    );
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          AppSheetBar(
            title: context.l10n.setlistAddSongs,
            closeIcon: CupertinoIcons.checkmark,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: AppSearchField(
              autofocus: true,
              hint: context.l10n.setlistSearchSong,
              clearLabel: context.l10n.songsSearchClear,
              onChanged: (query) =>
                  context.read<SongsBloc>().add(SongsQueryChanged(query)),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scroll,
              prototypeItem: songs.isEmpty || songs.first.match != null
                  ? null
                  : SongTile(song: songs.first, trailing: const SizedBox()),
              itemCount: songs.length,
              itemBuilder: (context, i) {
                final song = songs[i];
                final added = _added.contains(song.id);
                return SongTile(
                  song: song,
                  trailing: SwapAnimation(
                    child: Icon(
                      key: ValueKey(added),
                      added
                          ? CupertinoIcons.checkmark_circle_fill
                          : CupertinoIcons.plus_circle,
                      color: added
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),
                  onTap: () => _add(song.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
