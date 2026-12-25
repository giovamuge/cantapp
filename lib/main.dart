import 'package:cantapp/app/app.dart';
import 'package:cantapp/bootstrap.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:import_repository/import_repository.dart';
import 'package:library_database/library_database.dart';
import 'package:library_repository/library_repository.dart';
import 'package:library_storage/library_storage.dart';
import 'package:opened_files/opened_files.dart';
import 'package:page_scanner/page_scanner.dart';
import 'package:path_provider/path_provider.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:songbook_reader/songbook_reader.dart';
import 'package:voice_input/voice_input.dart';
import 'package:voice_repository/voice_repository.dart';

Future<void> main() => bootstrap(() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = LibraryDatabase(driftDatabase(name: 'cantapp'));
  final storage = LibraryStorage(
    support: getApplicationSupportDirectory,
    temporary: getTemporaryDirectory,
  );
  const scanner = PageScanner();
  final settingsRepository = SettingsRepository(database: database);
  return App(
    libraryRepository: LibraryRepository(database: database, storage: storage),
    settingsRepository: settingsRepository,
    importRepository: ImportRepository(
      storage: storage,
      scanner: scanner,
      reader: const SongbookReader(),
      pickFiles: FilePicker.pickFiles,
      openedFiles: const OpenedFiles(),
    ),
    voiceRepository: VoiceRepository(voiceInput: const VoiceInput()),
    // Read before the first frame: no flash of the wrong theme.
    settings: await settingsRepository.load(
      defaults: Settings.forLanguage(
        WidgetsBinding.instance.platformDispatcher.locale.languageCode,
      ),
    ),
  );
});
