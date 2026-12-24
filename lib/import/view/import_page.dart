import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/import/bloc/imports_bloc.dart';
import 'package:cantapp/import/cubit/import_flow_cubit.dart';
import 'package:cantapp/import/widgets/widgets.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:import_repository/import_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Adding songbooks, one step at a time: where they come from, how to scan
/// them, how the reading is going, the finished notebook.
class ImportPage extends StatelessWidget {
  const new({this.follow = false, super.key});

  /// Starts from the imports already running.
  final bool follow;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = ImportFlowCubit(
        importRepository: context.read<ImportRepository>(),
        following: [
          if (follow)
            for (final job in context.read<ImportsBloc>().state.jobs) job.id,
        ],
      );
      unawaited(cubit.checkScanner());
      return cubit;
    },
    child: const ImportView(),
  );
}

class ImportView extends StatefulWidget {
  @visibleForTesting
  const new({super.key});

  @override
  State<ImportView> createState() => _ImportViewState();
}

class _ImportViewState extends State<ImportView> {
  late ImportStep _step = context.read<ImportFlowCubit>().state.step;

  /// Which side the next step comes from.
  var _forward = true;

  void _onStep(BuildContext context, ImportFlowState state) => setState(() {
    _forward = state.step.index > _step.index;
    _step = state.step;
  });

  void _onStatus(BuildContext context, ImportFlowState state) {
    final l10n = context.l10n;
    final message = switch (state.status) {
      ImportFlowStatus.cameraDenied => l10n.importCameraDenied,
      ImportFlowStatus.pagesFailed => l10n.importPagesFailed,
      ImportFlowStatus.pickerFailed => l10n.importPickerFailed,
      ImportFlowStatus.ready || ImportFlowStatus.picking => null,
    };
    if (message != null) showMessage(context, message);
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ImportFlowCubit, ImportFlowState>(
        listenWhen: (previous, current) => previous.sources != current.sources,
        listener: (context, state) =>
            context.read<ImportsBloc>().add(ImportsSourcesAdded(state.sources)),
      ),
      BlocListener<ImportFlowCubit, ImportFlowState>(
        listenWhen: (previous, current) => previous.step != current.step,
        listener: _onStep,
      ),
      BlocListener<ImportFlowCubit, ImportFlowState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatus,
      ),
    ],
    child: Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: Motion.of(context, const Duration(milliseconds: 480)),
              switchInCurve: const Cubic(0.22, 0.9, 0.24, 1),
              switchOutCurve: const Cubic(0.22, 0.9, 0.24, 1).flipped,
              transitionBuilder: (child, animation) {
                final entering = child.key == ValueKey(_step);
                return SlideTransition(
                  position: Tween(
                    begin: Offset(entering == _forward ? 1 : -1, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                );
              },
              child: RepaintBoundary(
                key: ValueKey(_step),
                child: _Step(step: _step),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: EdgeFade(
              height: MediaQuery.paddingOf(context).top + pageBarHeight + 10,
            ),
          ),
          PageTop(
            child: Row(
              children: [
                if (_step == ImportStep.scanGuide)
                  GlassButton(
                    icon: CupertinoIcons.chevron_back,
                    label: context.l10n.back,
                    onTap: context.read<ImportFlowCubit>().startAgain,
                  ),
                const Spacer(),
                GlassButton(
                  icon: CupertinoIcons.xmark,
                  label: context.l10n.close,
                  onTap: () => Navigator.maybePop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Step extends StatelessWidget {
  const new({required this.step});

  final ImportStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ImportFlowCubit>();
    final state = context.watch<ImportFlowCubit>().state;
    return switch (step) {
      ImportStep.choose => ImportChooseStep(
        canScan: state.canScan,
        onScan: cubit.showScanGuide,
        onFiles: cubit.pickFiles,
        onPhotos: () =>
            cubit.pickPhotos(title: l10n.importPhotosName(DateTime.now())),
        onWrite: () => context.pushReplacement('/song/new'),
      ),
      ImportStep.scanGuide => ImportScanGuideStep(
        onStart: state.status == ImportFlowStatus.picking
            ? null
            : () => cubit.scanPages(title: l10n.importScanName(DateTime.now())),
      ),
      ImportStep.progress => ImportProgress(
        jobIds: state.jobIds,
        onRestart: cubit.startAgain,
      ),
    };
  }
}
