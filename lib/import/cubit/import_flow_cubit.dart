import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:import_repository/import_repository.dart';

part 'import_flow_state.dart';

/// Leads the user from where a songbook comes from to its reading.
class ImportFlowCubit extends Cubit<ImportFlowState> {
  /// Starts from the progress of [following], imports already running.
  new({required this._importRepository, List<int> following = const []})
    : super(
        ImportFlowState(
          step: following.isEmpty ? ImportStep.choose : ImportStep.progress,
          jobIds: following,
        ),
      );

  final ImportRepository _importRepository;

  Future<void> checkScanner() async {
    try {
      final canScan = await _importRepository.canScan();
      if (!isClosed) emit(state.copyWith(canScan: canScan));
    } on Exception catch (error, stackTrace) {
      if (!isClosed) addError(error, stackTrace);
    }
  }

  void showScanGuide() => emit(state.copyWith(step: ImportStep.scanGuide));

  void startAgain() => emit(state.copyWith(step: ImportStep.choose));

  Future<void> pickFiles() => _pick(_importRepository.pickFiles);

  /// [title] is for the songbook the photos will make.
  Future<void> pickPhotos({required String title}) =>
      _pickOne(() => _importRepository.pickPhotos(title: title));

  /// [title] is for the songbook the pages will make.
  Future<void> scanPages({required String title}) =>
      _pickOne(() => _importRepository.scanPages(title: title));

  Future<void> _pickOne(Future<ImportSource?> Function() pick) =>
      _pick(() async => [?await pick()]);

  /// Nothing changes when the user changes their mind.
  Future<void> _pick(Future<List<ImportSource>> Function() pick) async {
    if (state.status == ImportFlowStatus.picking) return;
    emit(state.copyWith(status: ImportFlowStatus.picking));
    try {
      final sources = await pick();
      if (isClosed) return;
      if (sources.isEmpty) {
        return emit(state.copyWith(status: ImportFlowStatus.ready));
      }
      emit(
        state.copyWith(
          step: ImportStep.progress,
          status: ImportFlowStatus.ready,
          sources: sources,
          jobIds: [for (final source in sources) source.id],
        ),
      );
    } on PagesException catch (error, stackTrace) {
      _fail(error, stackTrace, switch (error.error) {
        PagesError.cameraDenied => ImportFlowStatus.cameraDenied,
        PagesError.failed => ImportFlowStatus.pagesFailed,
      });
    } on Exception catch (error, stackTrace) {
      _fail(error, stackTrace, ImportFlowStatus.pickerFailed);
    }
  }

  void _fail(Object error, StackTrace stackTrace, ImportFlowStatus status) {
    if (isClosed) return;
    addError(error, stackTrace);
    emit(state.copyWith(status: status));
  }
}
