import 'package:drift/native.dart';
import 'package:library_database/library_database.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:test/test.dart';

void main() {
  group(SettingsRepository, () {
    late LibraryDatabase db;
    late SettingsRepository repository;

    setUp(() {
      db = LibraryDatabase(NativeDatabase.memory());
      repository = SettingsRepository(database: db);
    });

    tearDown(() => db.close());

    test('starts from the defaults', () async {
      expect(await repository.load(), const Settings());
    });

    test('calls chords as in the language of the user, until told', () async {
      Future<Notation> notation(String language) async =>
          (await repository.load(defaults: Settings.forLanguage(language)))
              .notation;
      expect(await notation('fr'), Notation.italian);
      expect(await notation('en'), Notation.english);
      await repository.save(const Settings());
      expect(await notation('en'), Notation.italian);
    });

    test('gives back what was saved, the last time', () async {
      const settings = Settings(
        theme: ThemePreference.dark,
        notation: Notation.english,
        fontScale: 1.5,
        showChords: false,
      );
      await repository.save(const Settings(fontScale: 2));
      await repository.save(settings);
      expect(await repository.load(), settings);
    });

    test('ignores values it does not know', () async {
      for (final (key, value) in [('themeMode', 'pink'), ('fontScale', '99')]) {
        await db
            .into(db.preferences)
            .insert(PreferencesCompanion.insert(key: key, value: value));
      }
      expect(
        await repository.load(),
        const Settings(fontScale: Settings.maxFontScale),
      );
    });
  });
}
