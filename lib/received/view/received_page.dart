import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/import/import.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/received/cubit/received_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:import_repository/import_repository.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// What someone sent, before it goes in the library.
class ReceivedPage extends StatelessWidget {
  const new({required this.source, super.key});

  final ImportSource source;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = ReceivedCubit(
        importRepository: context.read<ImportRepository>(),
        libraryRepository: context.read<LibraryRepository>(),
        source: source,
      );
      unawaited(cubit.read());
      return cubit;
    },
    child: const ReceivedView(),
  );
}

class ReceivedView extends StatelessWidget {
  @visibleForTesting
  const new({super.key});

  void _onState(BuildContext context, ReceivedState state) {
    switch (state) {
      case ReceivedAdded(:final id, :final alone):
        unawaited(HapticFeedback.mediumImpact());
        if (alone) {
          context.pushReplacement('/song/$id');
        } else {
          context.go('/books/$id');
        }
      case ReceivedReady(failed: true):
        showMessage(context, context.l10n.genericErrorTitle);
      case ReceivedReady() || ReceivedReading() || ReceivedFailure():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ReceivedCubit, ReceivedState>(
      listener: _onState,
      // The page leaves as it was.
      buildWhen: (_, current) => current is! ReceivedAdded,
      builder: (context, state) {
        final songbook = state is ReceivedReady ? state.songbook : null;
        return LargeTitlePage(
          title: switch (songbook?.title) {
            null => l10n.receivedTitle,
            '' => l10n.sharedSongbookTitle,
            final title => title,
          },
          // The number of songs belongs to the title.
          titleGap: state is ReceivedReady ? Space.s : Space.xl,
          actions: [
            GlassButton(
              icon: CupertinoIcons.xmark,
              label: l10n.close,
              onTap: () => Navigator.maybePop(context),
            ),
          ],
          bottom: state is ReceivedReady
              ? MainButton(
                  label: l10n.receivedAdd,
                  icon: CupertinoIcons.add,
                  onTap: state.adding
                      ? null
                      : () => context.read<ReceivedCubit>().add(
                          defaultTitle: l10n.sharedSongbookTitle,
                        ),
                )
              : null,
          slivers: switch (state) {
            ReceivedReady(:final songbook) => _songs(context, songbook),
            ReceivedFailure(:final error) => [
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: CupertinoIcons.exclamationmark_triangle,
                  title: l10n.importFailedTitle,
                  message: error.message(l10n),
                ),
              ),
            ],
            ReceivedReading() || ReceivedAdded() => const [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Progress()),
              ),
            ],
          },
        );
      },
    );
  }

  static List<Widget> _songs(
    BuildContext context,
    ImportedSongbook songbook,
  ) => [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.xl),
      sliver: SliverToBoxAdapter(
        child: Text(
          context.l10n.songCount(songbook.songs.length),
          style: AppText.body.copyWith(color: context.colors.secondary),
        ),
      ),
    ),
    SliverCard(
      sliver: SliverList.separated(
        itemCount: songbook.songs.length,
        separatorBuilder: (_, _) => const Hairline(indent: 16),
        itemBuilder: (_, i) => Arrival(
          index: i,
          child: _Song(song: songbook.songs[i]),
        ),
      ),
    ),
  ];
}

class _Song extends StatelessWidget {
  const new({required this.song});

  final SongDraft song;

  @override
  Widget build(BuildContext context) {
    final about = [?song.number, ?song.artist].join(', ');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(song.title, style: AppText.body),
          if (about.isNotEmpty)
            Text(
              about,
              style: AppText.callout.copyWith(color: context.colors.secondary),
            ),
        ],
      ),
    );
  }
}
