import 'package:drift/drift.dart';

part 'library_database.g.dart';

/// An imported source: a PDF, a scanned image, a text/ChordPro file, or a
/// collection received from another user.
@DataClassName('SongbookRow')
class Songbooks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();

  /// Path of the original file inside the app's private storage, relative to
  /// the library directory; null for received collections.
  TextColumn get sourceFile => text().nullable()();
  TextColumn get sourceKind => textEnum<StoredSourceKind>()();
  IntColumn get pageCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

enum StoredSourceKind { pdf, image, text, shared }

@DataClassName('SongRow')
class Songs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get songbookId => integer().nullable().references(
    Songbooks,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get title => text()();
  TextColumn get artist => text().nullable()();

  /// Number of the song in its songbook, as printed.
  TextColumn get number => text().nullable()();

  /// ChordPro source.
  TextColumn get body => text()();

  /// Lyrics without chords, kept for the full-text index.
  TextColumn get plainText => text()();
  TextColumn get songKey => text().nullable()();
  BoolColumn get hasChords => boolean().withDefault(const Constant(false))();
  IntColumn get pageStart => integer().nullable()();
  IntColumn get pageEnd => integer().nullable()();

  /// Where the sheet music of the song is in the original, as JSON; null when
  /// the song is words and chords.
  TextColumn get score => text().nullable()();

  /// Personal performance settings, remembered per song.
  IntColumn get transpose => integer().withDefault(const Constant(0))();
  IntColumn get capo => integer().withDefault(const Constant(0))();
  IntColumn get scrollSpeed => integer().withDefault(const Constant(0))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SetlistRow')
class Setlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SetlistEntryRow')
class SetlistEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get setlistId =>
      integer().references(Setlists, #id, onDelete: KeyAction.cascade)();
  IntColumn get songId =>
      integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  /// Whether the setlist has already gone past this song.
  BoolColumn get played => boolean().withDefault(const Constant(false))();
}

/// What a song is for: "Ingresso", "Offertorio", "Natale".
@DataClassName('CategoryRow')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// The name without capitals and accents: there is one of each.
  TextColumn get nameKey => text().unique()();
}

@DataClassName('SongCategoryRow')
class SongCategories extends Table {
  IntColumn get songId =>
      integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {categoryId, songId};

  @override
  bool get withoutRowId => true;
}

/// Key/value preferences, so settings live in the same transactional store.
@DataClassName('PreferenceRow')
class Preferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Songbooks,
    Songs,
    Setlists,
    SetlistEntries,
    Categories,
    SongCategories,
    Preferences,
  ],
)
class LibraryDatabase extends _$LibraryDatabase {
  new(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await m.createIndex(
        Index(
          'songs_songbook',
          'CREATE INDEX songs_songbook ON songs (songbook_id, number)',
        ),
      );
      await m.createIndex(
        Index(
          'setlist_entries_order',
          'CREATE INDEX setlist_entries_order '
              'ON setlist_entries (setlist_id, position)',
        ),
      );
      // External-content FTS5 index over title, artist and lyrics,
      // accent-insensitive, kept in sync by triggers.
      await customStatement('''
            CREATE VIRTUAL TABLE songs_fts USING fts5(
              title, artist, plain_text,
              content='songs', content_rowid='id',
              tokenize='unicode61 remove_diacritics 2'
            )''');
      await customStatement('''
            CREATE TRIGGER songs_ai AFTER INSERT ON songs BEGIN
              INSERT INTO songs_fts(rowid, title, artist, plain_text)
              VALUES (new.id, new.title, new.artist, new.plain_text);
            END''');
      await customStatement('''
            CREATE TRIGGER songs_ad AFTER DELETE ON songs BEGIN
              INSERT INTO songs_fts(songs_fts, rowid, title, artist, plain_text)
              VALUES ('delete', old.id, old.title, old.artist, old.plain_text);
            END''');
      await customStatement('''
            CREATE TRIGGER songs_au AFTER UPDATE OF title, artist, plain_text ON songs BEGIN
              INSERT INTO songs_fts(songs_fts, rowid, title, artist, plain_text)
              VALUES ('delete', old.id, old.title, old.artist, old.plain_text);
              INSERT INTO songs_fts(rowid, title, artist, plain_text)
              VALUES (new.id, new.title, new.artist, new.plain_text);
            END''');
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(setlistEntries, setlistEntries.played);
      if (from < 3) {
        await m.addColumn(songs, songs.score);
        await m.createTable(categories);
        await m.createTable(songCategories);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // The words of the index, to find the one meant by a mistyped one. A
      // view of the index: it holds nothing itself.
      await customStatement(
        'CREATE VIRTUAL TABLE IF NOT EXISTS temp.songs_vocab '
        "USING fts5vocab('main', 'songs_fts', 'row')",
      );
    },
  );
}
