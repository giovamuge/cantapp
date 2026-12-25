import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/import/bloc/imports_bloc.dart';
import 'package:cantapp/import/widgets/import_results.dart';
import 'package:cantapp/import/widgets/import_step_layout.dart';
import 'package:cantapp/import/widgets/page_being_read.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Follows some imports to the end: the page being read, what was found and
/// the finished notebook.
class ImportProgress extends StatefulWidget {
  const new({super.key, required this.jobIds, required this.onRestart});
  final List<int> jobIds;
  final VoidCallback onRestart;

  @override
  State<ImportProgress> createState() => _ImportProgressState();
}

class _ImportProgressState extends State<ImportProgress> {
  /// A short file is read in an instant: each step stays long enough to be
  /// seen.
  static const _dwell = Duration(milliseconds: 1100);

  /// Kept here too: finished jobs may be dismissed elsewhere.
  final _jobs = <int, ImportJob>{};
  var _current = 0;
  var _stage = 0;
  Timer? _timer;

  static int _stageOf(ImportJob job) => switch (job.phase) {
    ImportPhase.queued || ImportPhase.reading => 0,
    ImportPhase.analyzing => 1,
    ImportPhase.saving => 2,
    ImportPhase.done || ImportPhase.failed => 3,
  };

  ImportJob? get _job => _jobs[widget.jobIds[_current]];

  @override
  void initState() {
    super.initState();
    _take(context.read<ImportsBloc>().state.jobs);
    _advance();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _take(List<ImportJob> jobs) {
    for (final j in jobs) {
      if (widget.jobIds.contains(j.id)) _jobs[j.id] = j;
    }
  }

  /// One step at a time, never ahead of the import.
  void _advance() {
    if (_timer?.isActive ?? false) return;
    _timer = Timer(_dwell, () {
      final job = _job;
      if (!mounted || job == null) return;
      final failed = job.phase == ImportPhase.failed;
      if (_stage >= _stageOf(job)) {
        return; // The next change of the job starts again.
      }
      setState(() => _stage = failed ? 3 : _stage + 1);
      if (_stage < 3) {
        unawaited(HapticFeedback.selectionClick());
        _advance();
      } else if (_current < widget.jobIds.length - 1) {
        setState(() {
          _current++;
          _stage = 0;
        });
        _advance();
      } else {
        unawaited(
          failed ? HapticFeedback.heavyImpact() : HapticFeedback.mediumImpact(),
        );
        // Seen here to the end: no need to tell it again in the tabs.
        context.read<ImportsBloc>().add(const ImportsFinishedDismissed());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final job = _job;
    return BlocListener<ImportsBloc, ImportsState>(
      listener: (_, state) {
        setState(() => _take(state.jobs));
        _advance();
      },
      child: job == null
          ? const SizedBox()
          : _Progress(
              job: job,
              stage: _stage,
              index: _current,
              count: widget.jobIds.length,
              done: [
                for (final job in _jobs.values)
                  if (job.phase == ImportPhase.done) job,
              ],
              onRestart: widget.onRestart,
            ),
    );
  }
}

/// The work on one import, then how all of them went.
class _Progress extends StatelessWidget {
  const new({
    required this.job,
    required this.stage,
    required this.index,
    required this.count,
    required this.done,
    required this.onRestart,
  });

  final ImportJob job;
  final int stage;

  /// Which of the [count] imports [job] is.
  final int index;
  final int count;
  final List<ImportJob> done;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.of(context, const Duration(milliseconds: 520)),
      // One leaves before the other arrives: their words never overlap.
      switchInCurve: const Interval(0.4, 1, curve: Curves.easeOutCubic),
      switchOutCurve: const Interval(0.6, 1, curve: Curves.easeOut),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: stage < 3
          ? _Working(
              key: const ValueKey(#working),
              job: job,
              stage: stage,
              queue: count > 1
                  ? context.l10n.importQueue(index + 1, count)
                  : null,
            )
          : done.isEmpty
          ? ImportFailed(
              key: const ValueKey(#failed),
              job: job,
              onRestart: onRestart,
            )
          : done.length == 1 && count == 1
          ? ImportDone(key: const ValueKey(#done), job: done.single)
          : ImportDoneMany(
              key: const ValueKey(#many),
              done: done,
              failed: count - done.length,
            ),
    );
  }
}

class _Working extends StatelessWidget {
  const new({super.key, required this.job, required this.stage, this.queue});
  final ImportJob job;
  final int stage;
  final String? queue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ImportStepLayout(
      footer: Text(
        l10n.importCanClose,
        textAlign: TextAlign.center,
        style: AppText.callout.copyWith(color: context.colors.secondary),
      ),
      children: [
        const SizedBox(height: 12),
        PageBeingRead(
          job: job,
          reading: stage == 0,
          titles: stage == 2 ? job.titles : const [],
        ),
        const SizedBox(height: 32),
        ImportHeading(
          title: switch (stage) {
            0 => l10n.importReadingTitle,
            1 => l10n.importSearchingTitle,
            _ => l10n.importPreparingTitle,
          },
          message: queue ?? job.name,
        ),
        const SizedBox(height: 24),
        _StepRow(
          state: _StepState.of(0, stage),
          label: l10n.importStepPages,
          detail: job.pageCount > 0
              ? l10n.importStepPage(job.page, job.pageCount)
              : null,
          progress: job.progress,
        ),
        _StepRow(state: _StepState.of(1, stage), label: l10n.importStepSongs),
        _StepRow(
          state: _StepState.of(2, stage),
          label: l10n.importStepSongbook,
          detail: stage == 2 && job.songCount > 0
              ? l10n.songCount(job.songCount)
              : null,
        ),
      ],
    );
  }
}

enum _StepState {
  waiting,
  running,
  done;

  static _StepState of(int step, int stage) =>
      step < stage ? done : (step == stage ? running : waiting);
}

class _StepRow extends StatelessWidget {
  const new({
    required this.state,
    required this.label,
    this.detail,
    this.progress,
  });
  final _StepState state;
  final String label;
  final String? detail;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AnimatedOpacity(
        opacity: state == _StepState.waiting ? 0.45 : 1,
        duration: Motion.of(context, Motion.medium),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 24,
              child: RepaintBoundary(
                child: SwapAnimation(
                  child: switch (state) {
                    _StepState.waiting => Icon(
                      CupertinoIcons.circle,
                      key: const ValueKey(0),
                      size: 24,
                      color: c.secondary,
                    ),
                    _StepState.running => Padding(
                      key: const ValueKey(1),
                      padding: const EdgeInsets.all(2),
                      child: TweenAnimationBuilder(
                        tween: Tween<double>(end: progress ?? 0),
                        duration: Motion.of(context, Motion.medium),
                        builder: (_, value, _) => Progress(
                          radius: 10,
                          value: progress == null ? null : value,
                        ),
                      ),
                    ),
                    _StepState.done => Icon(
                      CupertinoIcons.checkmark_circle_fill,
                      key: const ValueKey(2),
                      size: 24,
                      color: c.accent,
                      semanticLabel: context.l10n.importStepDone,
                    ),
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text(label, style: AppText.body)),
            if (detail != null)
              Text(
                detail!,
                style: AppText.callout.copyWith(
                  color: c.secondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
