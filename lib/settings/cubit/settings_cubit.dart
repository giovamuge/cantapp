import 'package:bloc/bloc.dart';
import 'package:settings_repository/settings_repository.dart';

/// The settings in use. They change on screen at once and are saved behind it.
class SettingsCubit extends Cubit<Settings> {
  new({required this._settingsRepository, required Settings initial})
    : super(initial);

  final SettingsRepository _settingsRepository;

  Future<void> setTheme(ThemePreference theme) =>
      _change(state.copyWith(theme: theme));

  Future<void> setNotation(Notation notation) =>
      _change(state.copyWith(notation: notation));

  Future<void> setFontScale(double fontScale) =>
      _change(state.copyWith(fontScale: fontScale));

  Future<void> setShowChords({required bool showChords}) =>
      _change(state.copyWith(showChords: showChords));

  Future<void> _change(Settings settings) async {
    if (settings == state) return;
    emit(settings);
    try {
      await _settingsRepository.save(settings);
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }
}
