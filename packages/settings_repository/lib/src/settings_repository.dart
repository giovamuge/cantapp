import 'package:library_database/library_database.dart';
import 'package:settings_repository/src/settings.dart';
import 'package:song_format/song_format.dart';

/// Keeps the [Settings] in the same store as the library.
class SettingsRepository {
  const new({required this._database});

  final LibraryDatabase _database;

  // The names the published data already uses.
  static const _theme = 'themeMode';
  static const _notation = 'notation';
  static const _fontScale = 'fontScale';
  static const _showChords = 'showChords';

  /// The saved settings; what was never set or is not valid is as in
  /// [defaults].
  Future<Settings> load({Settings defaults = const Settings()}) async {
    final rows = await _database.select(_database.preferences).get();
    final saved = {for (final row in rows) row.key: row.value};
    return defaults.copyWith(
      theme: ThemePreference.values.asNameMap()[saved[_theme]],
      notation: Notation.values.asNameMap()[saved[_notation]],
      fontScale: double.tryParse(saved[_fontScale] ?? ''),
      showChords: saved[_showChords] != 'false',
    );
  }

  /// Saves all of [settings] at once.
  Future<void> save(Settings settings) => _database.batch((batch) {
    batch.insertAllOnConflictUpdate(_database.preferences, [
      for (final MapEntry(:key, :value) in {
        _theme: settings.theme.name,
        _notation: settings.notation.name,
        _fontScale: settings.fontScale.toStringAsFixed(2),
        _showChords: '${settings.showChords}',
      }.entries)
        PreferencesCompanion.insert(key: key, value: value),
    ]);
  });
}
