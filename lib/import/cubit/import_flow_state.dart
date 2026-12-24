part of 'import_flow_cubit.dart';

/// The steps of an import, in order.
enum ImportStep { choose, scanGuide, progress }

enum ImportFlowStatus {
  ready,

  /// The system is asking the user for files, photos or pages.
  picking,

  /// The user does not allow the camera.
  cameraDenied,

  /// The scanned pages or the photos could not be used.
  pagesFailed,

  /// The system could not ask at all.
  pickerFailed,
}

final class ImportFlowState extends Equatable {
  const new({
    this.step = ImportStep.choose,
    this.status = ImportFlowStatus.ready,
    this.canScan = true,
    this.sources = const [],
    this.jobIds = const [],
  });

  final ImportStep step;
  final ImportFlowStatus status;

  /// Whether this device can scan pages with its camera.
  final bool canScan;

  /// What the user has chosen, to be imported.
  final List<ImportSource> sources;

  /// The imports followed by the last step.
  final List<int> jobIds;

  ImportFlowState copyWith({
    ImportStep? step,
    ImportFlowStatus? status,
    bool? canScan,
    List<ImportSource>? sources,
    List<int>? jobIds,
  }) => ImportFlowState(
    step: step ?? this.step,
    status: status ?? this.status,
    canScan: canScan ?? this.canScan,
    sources: sources ?? this.sources,
    jobIds: jobIds ?? this.jobIds,
  );

  @override
  List<Object> get props => [step, status, canScan, sources, jobIds];
}
