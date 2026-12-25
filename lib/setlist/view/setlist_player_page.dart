import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/setlist/cubit/setlist_cubit.dart';
import 'package:cantapp/song/song.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Plays a setlist: one song per page, swipe or pedal to move on.
class SetlistPlayerPage extends StatelessWidget {
  const new({required this.setlistId, this.initialIndex = 0, super.key});

  final int setlistId;
  final int initialIndex;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SetlistCubit(
      libraryRepository: context.read<LibraryRepository>(),
      setlistId: setlistId,
    ),
    // The place is remembered from the first song on, not only at a swipe.
    child: BlocListener<SetlistCubit, SetlistState>(
      listenWhen: (previous, current) =>
          previous.items.isEmpty && current.items.isNotEmpty,
      listener: (context, state) => context.read<SetlistCubit>().moveTo(
        initialIndex.clamp(0, state.items.length - 1),
      ),
      child: SetlistPlayerView(initialIndex: initialIndex),
    ),
  );
}

class SetlistPlayerView extends StatefulWidget {
  @visibleForTesting
  const new({this.initialIndex = 0, super.key});

  final int initialIndex;

  @override
  State<SetlistPlayerView> createState() => _SetlistPlayerViewState();
}

class _SetlistPlayerViewState extends State<SetlistPlayerView>
    with PerformanceScreen {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int delta, int count) {
    final target = _index + delta;
    if (target < 0 || target >= count) return;
    _pages.animateToPage(
      target,
      duration: Motion.of(context, const Duration(milliseconds: 320)),
      curve: Motion.enter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SetlistCubit>().state;
    final items = state.items;
    if (items.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: LoadSwitcher(
          isLoading: state.status == SetlistStatus.loading,
          hasFailed: state.status == SetlistStatus.failure,
          child: EmptyState(
            icon: CupertinoIcons.music_note_list,
            title: context.l10n.setlistEmptyTitle,
            message: '',
          ),
        ),
      );
    }
    final index = _index.clamp(0, items.length - 1);
    final songId = items[index].song.id;
    return performanceLayout(
      bar: BlocProvider(
        key: ValueKey(songId),
        create: (context) => SongCubit(
          libraryRepository: context.read<LibraryRepository>(),
          songId: songId,
        ),
        child: SongBar(
          title: _Position(
            index: index,
            count: items.length,
            next: items.elementAtOrNull(index + 1)?.song.title,
          ),
        ),
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: items.length,
        onPageChanged: (i) {
          unawaited(HapticFeedback.selectionClick());
          setState(() => _index = i);
          unawaited(context.read<SetlistCubit>().moveTo(i));
        },
        itemBuilder: (_, i) => SongScope(
          key: ValueKey(items[i].entryId),
          songId: items[i].song.id,
          child: SongSheet(
            controlsVisible: chromeVisible,
            onTap: toggleChrome,
            onNext: () => _go(1, items.length),
            onPrevious: () => _go(-1, items.length),
          ),
        ),
      ),
    );
  }
}

/// Which song of the setlist this is, and what comes after it.
class _Position extends StatelessWidget {
  const new({required this.index, required this.count, required this.next});

  final int index;
  final int count;
  final String? next;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        context.l10n.setlistPosition(index + 1, count),
        style: AppText.headline,
      ),
      if (next case final title?)
        Text(
          context.l10n.setlistNext(title),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.caption.copyWith(color: context.colors.secondary),
        ),
    ],
  );
}
