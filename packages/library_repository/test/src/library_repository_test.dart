import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:library_database/library_database.dart';
import 'package:library_repository/library_repository.dart';
import 'package:library_storage/library_storage.dart';
import 'package:song_format/song_format.dart';
import 'package:song_package/song_package.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group(LibraryRepository, () {
    late Directory directory;
    late LibraryDatabase db;
    late LibraryStorage storage;
    late LibraryRepository repo;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('library_repository');
      db = LibraryDatabase(NativeDatabase.memory());
      storage = LibraryStorage(
        support: () async => directory,
        temporary: () async => directory,
      );
      repo = LibraryRepository(database: db, storage: storage);
    });

    tearDown(() async {
      await db.close();
      await directory.delete(recursive: true);
    });

    Future<int> seed() => repo.addSongbook(
      title: 'Libretto',
      kind: SourceKind.text,
      songs: const [
        NewSong(title: 'Santo', body: '[Do]Santo, santo il Signore'),
        NewSong(
          title: 'Gloria',
          body: "Gloria a Dio nell'alto dei cieli",
          artist: 'Frisina',
        ),
        NewSong(
          title: 'Perché tu sei con me',
          body: 'Solo tu sei il mio pastore',
        ),
      ],
    );

    test('categories: read, filtered, renamed into one, deleted', () async {
      Future<Map<String, int>> counts() async => {
        for (final c in await repo.watchCategories().first) c.name: c.songCount,
      };
      Future<int> idOf(String name) async =>
          (await repo.watchCategories().first)
              .firstWhere((c) => c.name == name)
              .id;
      final book = await repo.addSongbook(
        title: 'Canti',
        kind: SourceKind.text,
        songs: const [
          NewSong(title: 'Ponte', body: 'a', categories: ['Ingresso']),
          NewSong(title: 'Fiume', body: 'b', categories: ['INGRESSO', 'Lode']),
          NewSong(title: 'Monte', body: 'c'),
        ],
      );
      expect(await counts(), {'Ingresso': 2, 'Lode': 1});
      final ingresso = await idOf('Ingresso');
      final songs = await repo.watchSongs(categoryId: ingresso).first;
      expect(songs.map((s) => s.title), ['Fiume', 'Ponte']);
      final found = await repo
          .watchSongs(query: 'ponte', categoryId: await idOf('Lode'))
          .first;
      expect(found, isEmpty);

      final monte = (await repo.watchSongbookSongs(book).first).last.id;
      final natale = await repo.addCategory(' Natale ');
      await repo.setCategory(natale, monte, contains: true);
      await repo.setCategory(natale, monte, contains: true);
      expect(await repo.watchCategoriesOf(monte).first, {natale});
      await repo.setCategory(ingresso, songs.first.id, contains: false);
      await repo.renameCategory(await idOf('Lode'), 'natale');
      expect(await counts(), {'Ingresso': 1, 'Natale': 2});
      await repo.deleteCategory(natale);
      expect(await repo.watchCategoriesOf(monte).first, isEmpty);
      await repo.deleteSongbook(book);
      expect(await counts(), {'Ingresso': 0});
    });

    test('sheet music is kept as long as its original is', () async {
      const part = ScorePart(
        page: 2,
        left: 0.1,
        top: 0.2,
        right: 0.9,
        bottom: 0.8,
        ratio: 1.1,
      );
      Future<Song> add({String? sourceFile}) async {
        final book = await repo.addSongbook(
          title: 'Libretto',
          kind: SourceKind.pdf,
          sourceFile: sourceFile,
          songs: const [
            NewSong(title: 'Santo', body: '', score: [part]),
          ],
        );
        final songs = await repo.watchSongbookSongs(book).first;
        return (await repo.song(songs.single.id))!;
      }

      expect((await add(sourceFile: 'a.pdf')).score, [part]);
      expect((await add()).score, isEmpty);
    });

    test('full-text search ranks titles, ignores accents and chords', () async {
      await seed();
      Future<List<String>> search(String q) async =>
          (await repo.watchSongs(query: q).first).map((s) => s.title).toList();

      expect(await search('santo'), ['Santo']);
      expect(await search('perche'), [
        'Perché tu sei con me',
      ]); // accent-insensitive
      expect(await search('pastor'), [
        'Perché tu sei con me',
      ]); // prefix, lyrics
      expect(await search('frisina'), ['Gloria']);
      expect(await search('Do'), isEmpty); // chords are not indexed
      expect(await search('"); DROP TABLE songs; --'), isNotNull); // sanitized
    });

    group('search', () {
      Future<List<SongSummary>> search(String query) =>
          repo.watchSongs(query: query).first;
      Future<List<String>> titles(String query) async => [
        for (final song in await search(query)) song.title,
      ];

      setUp(
        () => repo.addSongbook(
          title: 'Canti',
          kind: SourceKind.text,
          songs: const [
            NewSong(
              title: 'Canzone del fiume',
              number: '9',
              body:
                  '{c: Strofa}\n[Em]Scende piano il [G]fiume\n'
                  'porta via le voci',
            ),
            NewSong(
              title: 'Ponte vecchio',
              number: '22',
              body: 'Ci vediamo a metà\ndove il fiume rallenta',
            ),
            NewSong(
              title: 'Neve leggera',
              number: '17',
              body: 'Cade piano sui tetti\ne 9 volte ritorna',
            ),
          ],
        ),
      );

      test('forgives slips, also in a word still to finish', () async {
        expect(await titles('fuime'), ['Canzone del fiume', 'Ponte vecchio']);
        expect(await titles('vechio'), ['Ponte vecchio']);
        expect(await titles('legera'), ['Neve leggera']);
        expect(await titles('ralenta'), ['Ponte vecchio']);
        expect(await titles('ralen'), ['Ponte vecchio']);
        expect(await titles('zzzzzz'), isEmpty);
      });

      test('a line remembered badly finds the song that has most', () async {
        expect(await titles('scende lento il fiume'), ['Canzone del fiume']);
        expect(await titles('fiume astronave galassia'), isEmpty);
      });

      test('finds by number, before the same number in the words', () async {
        expect(await titles('9'), ['Canzone del fiume', 'Neve leggera']);
        expect(await titles('22'), ['Ponte vecchio']);
      });

      test('says which line was found and where the words are', () async {
        final match = (await search('meta vediamo')).single.match!;
        expect(match.title, isEmpty);
        expect(match.line, 'Ci vediamo a metà');
        expect(
          [
            for (final mark in match.lineMarks)
              match.line!.substring(mark.start, mark.end),
          ],
          ['vediamo', 'metà'],
        );
        final inTitle = (await search('neve')).single.match!;
        expect(inTitle.title, [(start: 0, end: 4)]);
        expect(inTitle.line, isNull);
      });

      test('words in a row come first', () async {
        await repo.addSongbook(
          title: 'Altri',
          kind: SourceKind.text,
          songs: const [
            NewSong(title: 'Uno', body: 'mare mare, poi cielo cielo'),
            NewSong(title: 'Due', body: 'sotto un mare cielo di notte'),
          ],
        );
        expect(await titles('mare cielo'), ['Due', 'Uno']);
      });

      test('only among the favorites, and up to date', () async {
        final id = (await search('ponte')).single.id;
        final found = repo
            .watchSongs(query: 'fiume', favoritesOnly: true)
            .map((songs) => [for (final song in songs) song.id]);
        final seen = expectLater(
          found,
          emitsInOrder([
            isEmpty,
            [id],
          ]),
        );
        await pumpEventQueue();
        await repo.updatePerformance(id, favorite: true);
        await seen;
      });

      test('a large library answers at once', () async {
        final random = Random(1);
        String word() => String.fromCharCodes([
          for (var i = 0; i < 4 + random.nextInt(6); i++)
            97 + random.nextInt(26),
        ]);
        final words = [for (var i = 0; i < 15000; i++) word()];
        await repo.addSongbook(
          title: 'Grande',
          kind: SourceKind.text,
          songs: [
            for (var i = 0; i < 3000; i++)
              NewSong(
                title: 'Brano $i',
                body: [
                  for (var j = 0; j < 150; j++)
                    words[random.nextInt(words.length)],
                ].join(' '),
              ),
          ],
        );
        for (final query in ['fiume', 'fuime rallenta', 'a b c d e f']) {
          final watch = Stopwatch()..start();
          await search(query);
          // Loose, for slow machines: it is a small part of this.
          expect(watch.elapsedMilliseconds, lessThan(1000), reason: query);
          // For whoever runs it by hand.
          printOnFailure('$query: ${watch.elapsedMilliseconds} ms');
        }
      });
    });

    test(
      'updates keep the index in sync; deleting a songbook cascades',
      () async {
        final book = await seed();
        final santo = (await repo.watchSongs(query: 'santo').first).single;
        await repo.updateSongText(
          santo.id,
          title: 'Sanctus',
          body: '[G]Sanctus',
        );
        expect(await repo.watchSongs(query: 'santo').first, isEmpty);
        expect(
          (await repo.watchSongs(query: 'sanctus').first).single.hasChords,
          isTrue,
        );

        final setlist = await repo.createSetlist('Domenica');
        await repo.addToSetlist(setlist, santo.id);
        await repo.deleteSongbook(book);
        expect(await repo.watchSongs().first, isEmpty);
        expect(await repo.watchSetlistItems(setlist).first, isEmpty);
      },
    );

    test('setlist order', () async {
      await seed();
      final songs = await repo.watchSongs().first;
      final id = await repo.createSetlist('Prova');
      for (final s in songs) {
        await repo.addToSetlist(id, s.id);
      }
      final items = await repo.watchSetlistItems(id).first;
      await repo.reorderSetlist(items.reversed.map((i) => i.entryId).toList());
      final reordered = await repo.watchSetlistItems(id).first;
      expect(reordered.map((i) => i.song.id), songs.reversed.map((s) => s.id));
    });

    test('a setlist remembers the place it has got to', () async {
      await seed();
      final id = await repo.createSetlist('Prova');
      final other = await repo.createSetlist('Altra');
      for (final song in await repo.watchSongs().first) {
        await repo.addToSetlist(id, song.id);
        await repo.addToSetlist(other, song.id);
      }
      Future<List<bool>> played(int setlist) async => [
        for (final item in await repo.watchSetlistItems(setlist).first)
          item.played,
      ];
      final items = await repo.watchSetlistItems(id).first;

      await repo.setSetlistPlace(id, items[2].entryId);
      expect(await played(id), [true, true, false]);
      expect(await played(other), [false, false, false]);

      // An entry that is gone, or of another setlist, moves nothing.
      await repo.setSetlistPlace(id, 999);
      await repo.setSetlistPlace(other, items[2].entryId);
      expect(await played(id), [true, true, false]);
      expect(await played(other), [false, false, false]);

      await repo.setSetlistPlace(id, items.first.entryId);
      expect(await played(id), [false, false, false]);
    });

    test('keeps the setlists of a library made before places', () async {
      final old = LibraryDatabase(
        NativeDatabase.memory(
          setup: (raw) => raw
            ..execute(
              'CREATE TABLE setlist_entries '
              '(id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
              'setlist_id INTEGER NOT NULL, song_id INTEGER NOT NULL, '
              'position INTEGER NOT NULL)',
            )
            ..execute('CREATE TABLE songs (id INTEGER NOT NULL PRIMARY KEY)')
            ..execute('INSERT INTO setlist_entries VALUES (1, 1, 7, 0)')
            ..execute('PRAGMA user_version = 1'),
        ),
      );
      addTearDown(old.close);
      final entry = await old.select(old.setlistEntries).getSingle();
      expect(entry.songId, 7);
      expect(entry.played, isFalse);
      expect(await old.select(old.categories).get(), isEmpty);
    });

    test('exports only the words, in the order asked', () async {
      final book = await seed();
      final songs = await repo.watchSongbookSongs(book).first;
      final ids = [for (final s in songs.reversed) s.id];
      final path = await repo.exportSongs(name: 'Prova: 1/2', songIds: ids);
      expect(path, endsWith('Prova 12.cantapp'));
      final package = await decodePackage(File(path!).readAsBytesSync());
      expect(package.name, 'Prova: 1/2');
      expect(
        package.songs.map((s) => s.title),
        songs.reversed.map((s) => s.title),
      );
      expect(await repo.exportSongs(name: 'x', songIds: [99]), isNull);
      expect(await repo.exportSongbook(99, name: 'x'), isNull);
    });

    test('a songbook takes its original away with it', () async {
      final file = await storage.store(Stream.value([1, 2]), 'Canti.PDF');
      final id = await repo.addSongbook(
        title: 'Canti',
        kind: SourceKind.pdf,
        sourceFile: file,
        pageCount: 2,
        songs: const [NewSong(title: 'Ponte', body: 'Ci vediamo')],
      );
      expect(
        await repo.watchSongbook(id).first,
        Songbook(
          id: id,
          title: 'Canti',
          kind: SourceKind.pdf,
          hasOriginal: true,
          pageCount: 2,
          songCount: 1,
        ),
      );
      final song = (await repo.watchSongs().first).single;
      final full = await repo.watchSong(song.id).first;
      expect(full?.songbookTitle, 'Canti');
      expect(full?.originalKind, SourceKind.pdf);
      final path = await repo.originalPath(id);
      expect(File(path!).existsSync(), isTrue);
      await repo.deleteSongbook(id);
      expect(File(path).existsSync(), isFalse);
      expect(await repo.originalPath(id), isNull);
      expect(await repo.song(song.id), isNull);
    });

    test('changes how a song is played without touching the rest', () async {
      await seed();
      final id = (await repo.watchSongs(query: 'santo').first).single.id;
      await repo.updatePerformance(id, transpose: 2, favorite: true);
      await repo.updatePerformance(id, capo: 3, scrollSpeed: 5);
      final song = await repo.song(id);
      expect(
        (song?.transpose, song?.capo, song?.scrollSpeed, song?.favorite),
        (2, 3, 5, true),
      );
      expect((await repo.watchSongs(favoritesOnly: true).first).single.id, id);
    });

    test('a song added by hand goes after the printed ones', () async {
      final book = await repo.addSongbook(
        title: 'Canti',
        kind: SourceKind.pdf,
        songs: const [NewSong(title: 'Aria', body: 'Uno', pageStart: 3)],
      );
      await repo.addSong(
        const NewSong(title: 'Mio', body: '[G]Due'),
        songbookId: book,
      );
      final alone = await repo.addSong(
        const NewSong(title: 'Solo', body: 'Tre'),
      );
      final songs = await repo.watchSongbookSongs(book).first;
      expect(songs.map((s) => s.title), ['Aria', 'Mio']);
      expect(songs.last.hasChords, isTrue);
      expect((await repo.song(alone))!.songbookId, isNull);
      expect(await repo.watchSongs(query: 'tre').first, hasLength(1));
    });

    test('renames and deletes setlists, not their songs', () async {
      await seed();
      final song = (await repo.watchSongs().first).first;
      final id = await repo.createSetlist('Prova');
      await repo.addToSetlist(id, song.id);
      await repo.renameSetlist(id, 'Sabato');
      expect(await repo.watchSetlists().first, [
        Setlist(id: id, name: 'Sabato', songCount: 1),
      ]);
      final entry = (await repo.watchSetlistItems(id).first).single;
      await repo.removeFromSetlist(entry.entryId);
      expect(await repo.watchSetlistItems(id).first, isEmpty);
      await repo.deleteSetlist(id);
      expect(await repo.watchSetlist(id).first, isNull);
      expect(await repo.watchSongs().first, hasLength(3));
    });
  });
}
