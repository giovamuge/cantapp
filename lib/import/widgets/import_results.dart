import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/import/bloc/imports_bloc.dart';
import 'package:cantapp/import/widgets/import_error_message.dart';
import 'package:cantapp/import/widgets/import_step_layout.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songbook/songbook.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// The notebook lands on the page, ready to be named and opened.
class ImportDone extends StatelessWidget {
  const new({required this.job, super.key});

  final ImportJob job;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SongbookCubit(
      libraryRepository: context.read<LibraryRepository>(),
      songbookId: job.songbookId!,
    ),
    child: _FinishedNotebook(job: job),
  );
}

class _FinishedNotebook extends StatefulWidget {
  const new({required this.job});

  final ImportJob job;

  @override
  State<_FinishedNotebook> createState() => _FinishedNotebookState();
}

class _FinishedNotebookState extends State<_FinishedNotebook> {
  final GlobalKey<State<StatefulWidget>> _cover = GlobalKey();

  void _open(String title) {
    final box = _cover.currentContext?.findRenderObject();
    context.go(
      '/books/${widget.job.songbookId}',
      extra: BookOpening(
        songbookId: widget.job.songbookId!,
        title: title,
        songsLabel: context.l10n.songCount(widget.job.songCount),
        from: box is RenderBox
            ? box.localToGlobal(Offset.zero) & box.size
            : null,
        pressed: false,
      ),
    );
  }

  Future<void> _rename(String title) async {
    final cubit = context.read<SongbookCubit>();
    final name = await promptText(
      context,
      title: context.l10n.importNameTitle,
      initial: title,
    );
    if (name != null) await cubit.rename(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final job = widget.job;
    final title = context.select<SongbookCubit, String?>(
      (cubit) => cubit.state.songbook?.title,
    );
    if (title == null) return const SizedBox();
    return ImportStepLayout(
      footer: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: MainButton(
              label: l10n.importOpenSongbook,
              onTap: () => _open(title),
            ),
          ),
          const SizedBox(height: 4),
          _TextAction(
            label: l10n.importChangeName,
            onTap: () => _rename(title),
          ),
        ],
      ),
      children: [
        const SizedBox(height: 24),
        TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Motion.of(context, const Duration(milliseconds: 900)),
          curve: Curves.elasticOut,
          builder: (_, t, child) => Transform.translate(
            offset: Offset(0, -70 * (1 - t)),
            child: Transform.rotate(
              angle: -0.16 * (1 - t),
              child: Transform.scale(scale: 0.72 + 0.28 * t, child: child),
            ),
          ),
          child: SizedBox(
            key: _cover,
            width: 190,
            child: NotebookCover(
              songbookId: job.songbookId!,
              title: title,
              songsLabel: l10n.songCount(job.songCount),
            ),
          ),
        ),
        const SizedBox(height: 44),
        ImportHeading(
          title: l10n.importReadyTitle,
          message: _summary(l10n, job),
        ),
      ],
    );
  }

  static String _summary(AppLocalizations l10n, ImportJob job) {
    final songs = l10n.songCount(job.songCount);
    if (job.scoreCount == job.songCount) return l10n.importAllScores(songs);
    if (job.scoreCount > 0 && job.chordCount == 0) {
      return l10n.importSomeScores(songs, job.scoreCount);
    }
    return switch (job.chordCount) {
      0 => l10n.importOnlyLyrics(songs),
      final count when count == job.songCount => l10n.importAllChords(songs),
      final count => l10n.importSomeChords(songs, count),
    };
  }
}

/// Several notebooks at once.
class ImportDoneMany extends StatelessWidget {
  const new({super.key, required this.done, required this.failed});
  final List<ImportJob> done;
  final int failed;

  @override
  Widget build(BuildContext context) => ImportStepLayout(
    footer: SizedBox(
      width: double.infinity,
      child: MainButton(
        label: context.l10n.importGoToSongbooks,
        onTap: () => context.go('/books'),
      ),
    ),
    children: [
      const SizedBox(height: 60),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 24,
        children: [
          for (final j in done.take(6))
            NotebookThumb(songbookId: j.songbookId!, width: 84),
        ],
      ),
      const SizedBox(height: 44),
      ImportHeading(
        title: done.length == 1
            ? context.l10n.importReadyTitle
            : context.l10n.importReadyMany(done.length),
        message: failed == 0
            ? context.l10n.importTotal(
                context.l10n.songCount(done.fold(0, (n, j) => n + j.songCount)),
              )
            : context.l10n.importNotRead(failed),
      ),
    ],
  );
}

/// Nothing could be read, and why.
class ImportFailed extends StatelessWidget {
  const new({super.key, required this.job, required this.onRestart});
  final ImportJob job;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => ImportStepLayout(
    footer: SizedBox(
      width: double.infinity,
      child: MainButton(label: context.l10n.importRetry, onTap: onRestart),
    ),
    children: [
      const SizedBox(height: 88),
      Icon(
        CupertinoIcons.exclamationmark_circle,
        size: 64,
        color: context.colors.accent,
      ),
      const SizedBox(height: 24),
      ImportHeading(
        title: context.l10n.importFailedTitle,
        message: job.error?.message(context.l10n),
      ),
    ],
  );
}

class _TextAction extends StatelessWidget {
  const new({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Text(
        label,
        style: AppText.headline.copyWith(color: context.colors.accent),
      ),
    ),
  );
}
