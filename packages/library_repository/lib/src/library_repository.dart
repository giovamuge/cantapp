import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:library_database/library_database.dart';
import 'package:library_repository/src/models/models.dart';
import 'package:library_repository/src/song_search.dart';
import 'package:library_storage/library_storage.dart';
import 'package:song_format/song_format.dart';
import 'package:song_package/song_package.dart';

/// The user's library: songs, the songbooks they come from and setlists.
class LibraryRepository {
  const new({required LibraryDatabase database, required this._storage})
    : _db = database;

  final LibraryDatabase _db;
  final LibraryStorage _storage;

  static const _summaryColumns = '''
    s.id, s.title, s.artist, s.number, s.song_key, s.favorite, s.has_chords,
    s.score IS NOT NULL AS has_score,
    substr(s.plain_text, 1, 200) AS opening,
    b.title AS songbook_title''';
  static const _joinSongbook = 'LEFT JOIN songbooks b ON b.id = s.songbook_id';

  /// Songs by title or, with a [query], by how well they match it.
  ///
  /// The search is all on the device. It looks in titles, artists, lyrics and
  /// numbers, forgives slips of the finger and, when no song has all the
  /// words, gives those that have the most.
  Stream<List<SongSummary>> watchSongs({
    String query = '',
    bool favoritesOnly = false,
    int? categoryId,
  }) {
    final filter = _filter(
      favoritesOnly: favoritesOnly,
      categoryId: categoryId,
    );
    final words = searchWords(query);
    if (words.isNotEmpty) {
      return Stream.fromFuture(Future.wait(words.map(_searchWord)))
          .asyncExpand((words) => _search(words, filter: filter));
    }
    return _db
        .customSelect(
          'SELECT $_summaryColumns FROM songs s $_joinSongbook '
          '$filter'
          'ORDER BY s.title COLLATE NOCASE',
          readsFrom: {_db.songs, _db.songbooks, _db.songCategories},
        )
        .watch()
        .map((rows) => rows.map(_summary).toList(growable: false));
  }

  static String _inCategory(int id) =>
      's.id IN '
      '(SELECT song_id FROM song_categories WHERE category_id = $id)';

  static String _filter({required bool favoritesOnly, int? categoryId}) {
    final conditions = [
      if (favoritesOnly) 's.favorite = 1',
      if (categoryId != null) _inCategory(categoryId),
    ];
    return conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')} ';
  }

  Future<SearchWord> _searchWord(String word) async {
    final known = await _db
        .customSelect(
          'SELECT 1 FROM songs_vocab WHERE term >= ?1 '
          'AND term < ?1 || char(1114111) LIMIT 1',
          variables: [Variable.withString(word)],
        )
        .get();
    if (known.isNotEmpty) return SearchWord.typed(word);
    final vocabulary = await _db
        .customSelect('SELECT term FROM songs_vocab ORDER BY doc DESC')
        .map((row) => row.read<String>('term'))
        .get();
    return SearchWord.mistyped(word, closestTerms(word, vocabulary));
  }

  Stream<List<SongSummary>> _search(
    List<SearchWord> words, {
    required String filter,
  }) {
    final variables = <Variable>[];
    String bind(String value) {
      variables.add(Variable.withString(value));
      return '?${variables.length}';
    }

    // One row for each song and word it has, wherever it has it.
    final hits = [
      for (final (i, word) in words.indexed) ...[
        if (word.fts case final fts?)
          '''
          SELECT rowid AS id, $i AS word FROM songs_fts
          WHERE songs_fts MATCH ${bind(fts)}''',
        '''
        SELECT id, $i AS word FROM songs
        WHERE number = ${bind(word.text)} COLLATE NOCASE''',
      ],
    ].join(' UNION ');
    final any = words.map((word) => word.fts).nonNulls.join(' OR ');
    final ranked = any.isEmpty
        ? 'SELECT 0 AS id, 0 AS rank'
        : 'SELECT rowid AS id, bm25(songs_fts, 10.0, 4.0, 1.0) AS rank '
              'FROM songs_fts WHERE songs_fts MATCH ${bind(any)}';
    final phrase = bind('"${words.map((word) => word.text).join(' ')}"*');
    final numbers = words.map((word) => bind(word.text)).join(', ');
    return _db
        .customSelect(
          'WITH hits AS ($hits), '
          'found AS (SELECT h.id, count(*) AS words FROM hits h '
          'JOIN songs s ON s.id = h.id '
          '$filter'
          'GROUP BY h.id), '
          'ranked AS MATERIALIZED ($ranked), '
          'together AS MATERIALIZED (SELECT rowid AS id FROM songs_fts '
          'WHERE songs_fts MATCH $phrase) '
          'SELECT $_summaryColumns, s.plain_text FROM found '
          'JOIN songs s ON s.id = found.id $_joinSongbook '
          'LEFT JOIN ranked ON ranked.id = s.id '
          'WHERE found.words = (SELECT max(words) FROM found) '
          'AND found.words * 2 >= ${words.length} '
          'ORDER BY '
          'coalesce(s.number COLLATE NOCASE IN ($numbers), 0) DESC, '
          's.id IN (SELECT id FROM together) DESC, '
          'ranked.rank LIMIT 100',
          variables: variables,
          readsFrom: {_db.songs, _db.songbooks, _db.songCategories},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              _summary(
                row,
                match: findMatch(
                  words,
                  title: row.read<String>('title'),
                  lyrics: row.read<String>('plain_text'),
                ),
              ),
          ],
        );
  }

  /// A song, or null once it is deleted.
  Stream<Song?> watchSong(int id) =>
      _songs(where: _db.songs.id.equals(id)).watchSingleOrNull();

  /// A song, or null when there is none with this [id].
  Future<Song?> song(int id) =>
      _songs(where: _db.songs.id.equals(id)).getSingleOrNull();

  Selectable<Song> _songs({
    required Expression<bool> where,
    List<OrderingTerm> orderBy = const [],
  }) =>
      (_db.select(_db.songs).join([
              leftOuterJoin(
                _db.songbooks,
                _db.songbooks.id.equalsExp(_db.songs.songbookId),
              ),
            ])
            ..where(where)
            ..orderBy(orderBy))
          .map(
            (row) => _song(
              row.readTable(_db.songs),
              row.readTableOrNull(_db.songbooks),
            ),
          );

  static Song _song(SongRow song, SongbookRow? book) => Song(
    id: song.id,
    title: song.title,
    body: song.body,
    artist: song.artist,
    number: song.number,
    songKey: song.songKey,
    pageStart: song.pageStart,
    songbookId: song.songbookId,
    songbookTitle: book?.title,
    originalKind: book?.sourceFile == null ? null : _kind(book!.sourceKind),
    transpose: song.transpose,
    capo: song.capo,
    scrollSpeed: song.scrollSpeed,
    favorite: song.favorite,
    score: book?.sourceFile == null ? const [] : _score(song.score),
  );

  static List<ScorePart> _score(String? json) => json == null
      ? const []
      : [
          for (final part in jsonDecode(json) as List)
            ?ScorePart.fromJson(part),
        ];

  static SourceKind _kind(StoredSourceKind kind) => switch (kind) {
    StoredSourceKind.pdf => SourceKind.pdf,
    StoredSourceKind.image => SourceKind.image,
    StoredSourceKind.text => SourceKind.text,
    StoredSourceKind.shared => SourceKind.shared,
  };

  static StoredSourceKind _storedKind(SourceKind kind) => switch (kind) {
    SourceKind.pdf => StoredSourceKind.pdf,
    SourceKind.image => StoredSourceKind.image,
    SourceKind.text => StoredSourceKind.text,
    SourceKind.shared => StoredSourceKind.shared,
  };

  // Songbooks

  /// All the songbooks, the most recent first.
  Stream<List<Songbook>> watchSongbooks() => _songbooks().watch();

  /// A songbook, or null once it is deleted.
  Stream<Songbook?> watchSongbook(int id) =>
      _songbooks(id: id).watchSingleOrNull();

  Selectable<Songbook> _songbooks({int? id}) {
    final count = _db.songs.id.count();
    final query =
        _db.select(_db.songbooks).join([
            leftOuterJoin(
              _db.songs,
              _db.songs.songbookId.equalsExp(_db.songbooks.id),
              useColumns: false,
            ),
          ])
          ..addColumns([count])
          ..groupBy([_db.songbooks.id])
          ..orderBy([OrderingTerm.desc(_db.songbooks.createdAt)]);
    if (id != null) query.where(_db.songbooks.id.equals(id));
    return query.map((row) {
      final book = row.readTable(_db.songbooks);
      return Songbook(
        id: book.id,
        title: book.title,
        kind: _kind(book.sourceKind),
        hasOriginal: book.sourceFile != null,
        pageCount: book.pageCount,
        songCount: row.read(count) ?? 0,
      );
    });
  }

  /// Where the original of a songbook is, or null when it is not there.
  Future<String?> originalPath(int songbookId) async {
    final file = await _sourceFile(songbookId);
    if (file == null) return null;
    final path = await _storage.resolve(file);
    return await _storage.contains(file) ? path : null;
  }

  Future<String?> _sourceFile(int songbookId) async {
    final query = _db.select(_db.songbooks)
      ..where((b) => b.id.equals(songbookId));
    return (await query.getSingleOrNull())?.sourceFile;
  }

  /// The songs of a songbook, as they are printed; those added by hand, which
  /// have no page, at the end.
  Stream<List<SongSummary>> watchSongbookSongs(int songbookId) => _db
      .customSelect(
        'SELECT $_summaryColumns FROM songs s $_joinSongbook '
        'WHERE s.songbook_id = ? '
        'ORDER BY s.page_start IS NULL, s.page_start, s.id',
        variables: [Variable.withInt(songbookId)],
        readsFrom: {_db.songs, _db.songbooks},
      )
      .watch()
      .map((rows) => rows.map(_summary).toList(growable: false));

  // Categories

  /// All the categories by name, with how many songs each has.
  Stream<List<Category>> watchCategories() => _db
      .customSelect(
        'SELECT c.id, c.name, count(sc.song_id) AS songs FROM categories c '
        'LEFT JOIN song_categories sc ON sc.category_id = c.id '
        'GROUP BY c.id ORDER BY c.name_key',
        readsFrom: {_db.categories, _db.songCategories},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            Category(
              id: r.read<int>('id'),
              name: r.read<String>('name'),
              songCount: r.read<int>('songs'),
            ),
        ],
      );

  /// The ids of the categories a song is in.
  Stream<Set<int>> watchCategoriesOf(int songId) =>
      (_db.select(_db.songCategories)..where((c) => c.songId.equals(songId)))
          .watch()
          .map((rows) => {for (final row in rows) row.categoryId});

  /// The category with this [name], made if there is none.
  Future<int> addCategory(String name) => _db.transaction(() async {
    final key = _categoryKey(name);
    final known = await (_db.select(
      _db.categories,
    )..where((c) => c.nameKey.equals(key))).getSingleOrNull();
    return known?.id ??
        await _db
            .into(_db.categories)
            .insert(
              CategoriesCompanion.insert(name: name.trim(), nameKey: key),
            );
  });

  static String _categoryKey(String name) {
    final words = titleWords(name);
    return words.isEmpty ? name.trim() : words;
  }

  /// Puts a song in a category or takes it out.
  Future<void> setCategory(
    int categoryId,
    int songId, {
    required bool contains,
  }) => contains
      ? _putIn(categoryId, songId)
      : (_db.delete(_db.songCategories)..where(
              (c) => c.categoryId.equals(categoryId) & c.songId.equals(songId),
            ))
            .go();

  Future<void> _putIn(int categoryId, int songId) => _db
      .into(_db.songCategories)
      .insert(
        SongCategoriesCompanion.insert(songId: songId, categoryId: categoryId),
        mode: InsertMode.insertOrIgnore,
      );

  /// Gives a category another name. When there is already one with it, the two
  /// become one, whose id is given back.
  Future<int> renameCategory(int id, String name) => _db.transaction(() async {
    final key = _categoryKey(name);
    final same =
        await (_db.select(_db.categories)
              ..where((c) => c.nameKey.equals(key) & c.id.equals(id).not()))
            .getSingleOrNull();
    if (same == null) {
      await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(name: Value(name.trim()), nameKey: Value(key)),
      );
      return id;
    }
    await _db.customUpdate(
      'INSERT OR IGNORE INTO song_categories (song_id, category_id) '
      'SELECT song_id, ?1 FROM song_categories WHERE category_id = ?2',
      variables: [Variable.withInt(same.id), Variable.withInt(id)],
      updates: {_db.songCategories},
    );
    await deleteCategory(id);
    return same.id;
  });

  /// Deletes a category; its songs stay.
  Future<void> deleteCategory(int id) =>
      (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();

  // Sharing

  /// Writes songs as a `.cantapp` file and returns its path. Only the text the
  /// app extracted travels; originals never leave the app.
  ///
  /// Null when none of the songs is there any more.
  Future<String?> exportSongs({
    required String name,
    required List<int> songIds,
  }) async {
    final songs = await _songs(where: _db.songs.id.isIn(songIds)).get();
    final byId = {for (final song in songs) song.id: song};
    return await _export(name, [for (final id in songIds) ?byId[id]]);
  }

  /// [exportSongs] with all the songs of a songbook.
  Future<String?> exportSongbook(
    int songbookId, {
    required String name,
  }) async => await _export(
    name,
    await _songs(
      where: _db.songs.songbookId.equals(songbookId),
      orderBy: [
        OrderingTerm.asc(_db.songs.pageStart, nulls: NullsOrder.last),
        OrderingTerm.asc(_db.songs.id),
      ],
    ).get(),
  );

  Future<String?> _export(String name, List<Song> songs) async {
    if (songs.isEmpty) return null;
    final bytes = await encodePackage(
      SongPackage(
        name: name,
        songs: [
          for (final s in songs)
            PackagedSong(
              title: s.title,
              body: s.body,
              artist: s.artist,
              number: s.number,
              songKey: s.songKey,
            ),
        ],
      ),
    );
    final safeName = name
        .replaceAll(RegExp(r'[^\p{L}\p{N} _-]', unicode: true), '')
        .trim();
    return await _storage.writeTemporary(
      '${safeName.isEmpty ? 'Cantapp' : safeName}.$songPackageExtension',
      bytes,
    );
  }

  // Changes

  /// Creates a songbook and its songs atomically.
  Future<int> addSongbook({
    required String title,
    required SourceKind kind,
    required List<NewSong> songs,
    String? sourceFile,
    int pageCount = 0,
  }) => _db.transaction(() async {
    final id = await _db
        .into(_db.songbooks)
        .insert(
          SongbooksCompanion.insert(
            title: title,
            sourceKind: _storedKind(kind),
            sourceFile: Value(sourceFile),
            pageCount: Value(pageCount),
          ),
        );
    // In their order, which is the one they are read in.
    await _db.batch((b) {
      b.insertAll(_db.songs, [
        for (final s in songs) _companion(s, songbookId: id),
      ]);
    });
    if (songs.any((s) => s.categories.isNotEmpty)) {
      final songId = _db.songs.id;
      final ids =
          await (_db.selectOnly(_db.songs)
                ..addColumns([songId])
                ..where(_db.songs.songbookId.equals(id))
                ..orderBy([OrderingTerm.asc(songId)]))
              .map((row) => row.read(songId)!)
              .get();
      final known = <String, int>{};
      for (final (i, song) in songs.indexed) {
        for (final name in song.categories) {
          await _putIn(known[name] ??= await addCategory(name), ids[i]);
        }
      }
    }
    return id;
  });

  /// Adds one song, on its own or at the end of a songbook.
  Future<int> addSong(NewSong song, {int? songbookId}) =>
      _db.transaction(() => _insertSong(song, songbookId: songbookId));

  Future<int> _insertSong(NewSong song, {int? songbookId}) async {
    final id = await _db
        .into(_db.songs)
        .insert(_companion(song, songbookId: songbookId));
    for (final name in song.categories) {
      await _putIn(await addCategory(name), id);
    }
    return id;
  }

  SongsCompanion _companion(NewSong s, {int? songbookId}) {
    final doc = SongDocument.parse(s.body);
    return SongsCompanion.insert(
      songbookId: Value(songbookId),
      title: s.title,
      artist: Value(s.artist),
      number: Value(s.number),
      body: s.body,
      plainText: doc.plainText,
      songKey: Value(s.songKey),
      hasChords: Value(doc.hasChords),
      pageStart: Value(s.pageStart),
      pageEnd: Value(s.pageEnd),
      score: Value(s.score.isEmpty ? null : jsonEncode(s.score)),
    );
  }

  /// Changes the words of a song.
  Future<void> updateSongText(
    int id, {
    required String title,
    required String body,
    String? artist,
  }) {
    final doc = SongDocument.parse(body);
    return (_db.update(_db.songs)..where((s) => s.id.equals(id))).write(
      SongsCompanion(
        title: Value(title),
        artist: Value(artist),
        body: Value(body),
        plainText: Value(doc.plainText),
        hasChords: Value(doc.hasChords),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Changes how a song is played; what is null stays as it is.
  Future<void> updatePerformance(
    int id, {
    int? transpose,
    int? capo,
    int? scrollSpeed,
    bool? favorite,
  }) => (_db.update(_db.songs)..where((s) => s.id.equals(id))).write(
    SongsCompanion(
      transpose: Value.absentIfNull(transpose),
      capo: Value.absentIfNull(capo),
      scrollSpeed: Value.absentIfNull(scrollSpeed),
      favorite: Value.absentIfNull(favorite),
    ),
  );

  /// Deletes a song, from setlists too.
  Future<void> deleteSong(int id) =>
      (_db.delete(_db.songs)..where((s) => s.id.equals(id))).go();

  /// Gives a songbook another title.
  Future<void> renameSongbook(int id, String title) =>
      (_db.update(_db.songbooks)..where((b) => b.id.equals(id))).write(
        SongbooksCompanion(title: Value(title)),
      );

  /// Deletes a songbook, its songs and its original.
  Future<void> deleteSongbook(int id) async {
    final file = await _sourceFile(id);
    await (_db.delete(_db.songbooks)..where((b) => b.id.equals(id))).go();
    if (file != null) await _storage.delete(file);
  }

  // Setlists

  /// All the setlists, the most recent first.
  Stream<List<Setlist>> watchSetlists() => _setlists().watch();

  /// A setlist, or null once it is deleted.
  Stream<Setlist?> watchSetlist(int id) =>
      _setlists(id: id).watchSingleOrNull();

  Selectable<Setlist> _setlists({int? id}) {
    final count = _db.setlistEntries.id.count();
    final query =
        _db.select(_db.setlists).join([
            leftOuterJoin(
              _db.setlistEntries,
              _db.setlistEntries.setlistId.equalsExp(_db.setlists.id),
              useColumns: false,
            ),
          ])
          ..addColumns([count])
          ..groupBy([_db.setlists.id])
          ..orderBy([OrderingTerm.desc(_db.setlists.createdAt)]);
    if (id != null) query.where(_db.setlists.id.equals(id));
    return query.map((row) {
      final setlist = row.readTable(_db.setlists);
      return Setlist(
        id: setlist.id,
        name: setlist.name,
        songCount: row.read(count) ?? 0,
      );
    });
  }

  /// The songs of a setlist, in order.
  Stream<List<SetlistItem>> watchSetlistItems(int setlistId) => _db
      .customSelect(
        'SELECT e.id AS entry_id, e.played, $_summaryColumns '
        'FROM setlist_entries e '
        'JOIN songs s ON s.id = e.song_id $_joinSongbook '
        'WHERE e.setlist_id = ? ORDER BY e.position',
        variables: [Variable.withInt(setlistId)],
        readsFrom: {_db.setlistEntries, _db.songs, _db.songbooks},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            SetlistItem(
              entryId: r.read<int>('entry_id'),
              song: _summary(r),
              played: r.read<bool>('played'),
            ),
        ],
      );

  /// Creates an empty setlist and returns its id.
  Future<int> createSetlist(String name) =>
      _db.into(_db.setlists).insert(SetlistsCompanion.insert(name: name));

  /// Gives a setlist another name.
  Future<void> renameSetlist(int id, String name) => (_db.update(
    _db.setlists,
  )..where((s) => s.id.equals(id))).write(SetlistsCompanion(name: Value(name)));

  /// Deletes a setlist; its songs stay in the library.
  Future<void> deleteSetlist(int id) =>
      (_db.delete(_db.setlists)..where((s) => s.id.equals(id))).go();

  /// Puts a song at the end of a setlist.
  Future<void> addToSetlist(int setlistId, int songId) =>
      _db.transaction(() async {
        final max = _db.setlistEntries.position.max();
        final last =
            await (_db.selectOnly(_db.setlistEntries)
                  ..addColumns([max])
                  ..where(_db.setlistEntries.setlistId.equals(setlistId)))
                .map((r) => r.read(max))
                .getSingle();
        await _db
            .into(_db.setlistEntries)
            .insert(
              SetlistEntriesCompanion.insert(
                setlistId: setlistId,
                songId: songId,
                position: (last ?? -1) + 1,
              ),
            );
      });

  /// Rewrites positions to match [entryIds] in order.
  Future<void> reorderSetlist(List<int> entryIds) => _db.batch((b) {
    for (var i = 0; i < entryIds.length; i++) {
      b.update(
        _db.setlistEntries,
        SetlistEntriesCompanion(position: Value(i)),
        where: (e) => e.id.equals(entryIds[i]),
      );
    }
  });

  /// Remembers that a setlist has got to [entryId]: the songs before it count
  /// as played, the others do not.
  Future<void> setSetlistPlace(int setlistId, int entryId) => _db.customUpdate(
    'UPDATE setlist_entries SET played = position < '
    '(SELECT position FROM setlist_entries WHERE id = ?1 AND setlist_id = ?2) '
    'WHERE setlist_id = ?2 '
    'AND EXISTS '
    '(SELECT 1 FROM setlist_entries WHERE id = ?1 AND setlist_id = ?2)',
    variables: [Variable.withInt(entryId), Variable.withInt(setlistId)],
    updates: {_db.setlistEntries},
    updateKind: UpdateKind.update,
  );

  /// Takes an entry out of its setlist.
  Future<void> removeFromSetlist(int entryId) =>
      (_db.delete(_db.setlistEntries)..where((e) => e.id.equals(entryId))).go();

  static SongSummary _summary(QueryRow r, {SearchMatch? match}) => SongSummary(
    match: match,
    id: r.read<int>('id'),
    title: r.read<String>('title'),
    artist: r.readNullable<String>('artist'),
    number: r.readNullable<String>('number'),
    songbookTitle: r.readNullable<String>('songbook_title'),
    songKey: r.readNullable<String>('song_key'),
    favorite: r.read<bool>('favorite'),
    hasChords: r.read<bool>('has_chords'),
    hasScore: r.read<bool>('has_score'),
    firstLine: _firstSungLine(
      r.read<String>('opening'),
      title: r.read<String>('title'),
    ),
  );

  /// [opening] is the start of the lyrics: section labels and a repeated
  /// title say nothing new in a list.
  static String? _firstSungLine(String opening, {required String title}) {
    for (final line in opening.split('\n')) {
      final text = line.trim();
      if (text.isEmpty ||
          sectionLabel.hasMatch(text) ||
          text.toLowerCase() == title.toLowerCase()) {
        continue;
      }
      return text;
    }
    return null;
  }
}
