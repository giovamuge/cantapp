import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/import/bloc/imports_bloc.dart';
import 'package:cantapp/import/widgets/import_error_message.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Progress of running imports, visible from every tab.
class ImportBanner extends StatelessWidget {
  const new({super.key});

  static bool _hasNewlyFinished(ImportsState previous, ImportsState current) =>
      _newlyFinished(previous, current).isNotEmpty;

  static Iterable<ImportJob> _newlyFinished(
    ImportsState previous,
    ImportsState current,
  ) {
    final running = {
      for (final job in previous.jobs)
        if (!job.isFinished) job.id,
    };
    return current.jobs.where(
      (job) => job.isFinished && running.contains(job.id),
    );
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ImportsBloc, ImportsState>(
    // A tap on the phone when an import ends: it can take a while and the
    // user may be looking elsewhere in the app.
    listenWhen: _hasNewlyFinished,
    listener: (_, state) => unawaited(
      state.jobs.lastWhere((job) => job.isFinished).phase == ImportPhase.failed
          ? HapticFeedback.heavyImpact()
          : HapticFeedback.mediumImpact(),
    ),
    builder: (context, state) => AnimatedSize(
      duration: Motion.of(context, Motion.medium),
      curve: Motion.enter,
      alignment: Alignment.topCenter,
      child: state.jobs.isEmpty
          ? const SizedBox(width: double.infinity)
          // Back to the pages being read.
          : GestureDetector(
              onTap: () => context.push('/import?follow'),
              child: _Jobs(jobs: state.jobs),
            ),
    ),
  );
}

class _Jobs extends StatelessWidget {
  const new({required this.jobs});

  final List<ImportJob> jobs;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(26)),
        ),
        shadows: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final job in jobs) _JobRow(key: ValueKey(job.id), job: job),
            if (jobs.every((job) => job.isFinished))
              Align(
                alignment: Alignment.centerRight,
                child: CupertinoButton(
                  onPressed: () => context.read<ImportsBloc>().add(
                    const ImportsFinishedDismissed(),
                  ),
                  child: Text(context.l10n.close),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _JobRow extends StatelessWidget {
  const new({required this.job, super.key});

  final ImportJob job;

  static String _status(AppLocalizations l10n, ImportJob job) =>
      switch (job.phase) {
        ImportPhase.queued => l10n.importPhaseQueued,
        ImportPhase.reading => switch (job.progress) {
          null => l10n.importPhaseReading,
          final progress => l10n.importPhasePages((progress * 100).round()),
        },
        ImportPhase.analyzing => l10n.importPhaseAnalyzing,
        ImportPhase.saving => l10n.importPhaseSaving,
        ImportPhase.done => l10n.importPhaseDone(job.songCount),
        ImportPhase.failed =>
          job.error?.message(l10n) ?? l10n.genericErrorTitle,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 20,
            child: SwapAnimation(
              child: switch (job.phase) {
                ImportPhase.done => Icon(
                  CupertinoIcons.checkmark_circle_fill,
                  key: const ValueKey('done'),
                  size: 20,
                  color: scheme.primary,
                ),
                ImportPhase.failed => Icon(
                  CupertinoIcons.exclamationmark_circle_fill,
                  key: const ValueKey('failed'),
                  size: 20,
                  color: scheme.error,
                ),
                _ => Progress(
                  key: const ValueKey('busy'),
                  radius: 10,
                  width: 2.5,
                  value: job.progress,
                ),
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                Text(_status(l10n, job), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          if (job.songbookId case final id?)
            if (job.phase == ImportPhase.done)
              CupertinoButton(
                onPressed: () => context.go('/books/$id'),
                child: Text(l10n.importOpen),
              ),
        ],
      ),
    );
  }
}
