import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:import_repository/import_repository.dart';
import 'package:library_storage/library_storage.dart';
import 'package:mocktail/mocktail.dart';
import 'package:opened_files/opened_files.dart';
import 'package:page_scanner/page_scanner.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:song_package/song_package.dart';
import 'package:songbook_reader/songbook_reader.dart';

class _MockPageScanner extends Mock implements PageScanner;

class _MockOpenedFiles extends Mock implements OpenedFiles;

void main() {
  group(ImportRepository, () {
    late Directory directory;
    late PageScanner scanner;
    late OpenedFiles openedFiles;
    late LibraryStorage storage;
    late ImportRepository repository;
    late List<ReadingProgress> progress;

    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await pdfrxInitialize();
    });

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('import_repository');
      scanner = _MockPageScanner();
      openedFiles = _MockOpenedFiles();
      storage = LibraryStorage(
        support: () async => directory,
        temporary: () async => directory,
      );
      progress = [];
      repository = ImportRepository(
        storage: storage,
        scanner: scanner,
        reader: SongbookReader(scanner: scanner),
        pickFiles: ({type = FileType.any, allowedExtensions}) async => const [],
        openedFiles: openedFiles,
      );
    });

    tearDown(() => directory.delete(recursive: true));

    ImportSource file(String name, List<int> bytes) {
      final path = p.join(directory.path, 'source_$name');
      File(path).writeAsBytesSync(bytes);
      return ImportSource.temporary(path, name: name);
    }

    Future<ImportedSongbook> read(ImportSource source) =>
        repository.read(source, onProgress: progress.add);

    Matcher fails(ImportError error) =>
        throwsA(isA<ImportException>().having((e) => e.error, 'error', error));

    test('gives the files opened with the app, by their name', () async {
      when(() => openedFiles.paths)
          .thenAnswer((_) => Stream.value('/tmp/x/Canti.cantapp'));
      expect((await repository.received.single).name, 'Canti.cantapp');
    });

    test('reads a text and deletes its temporary copy', () async {
      final book = await read(
        file(
          'Serata.txt',
          'LUCE DEL MATTINO\n\nDo      Sol\nApri piano le finestre\n'.codeUnits,
        ),
      );
      expect(book.title, 'Serata');
      expect(book.kind, ImportedKind.text);
      expect(book.songs.single.hasChords, isTrue);
      expect(progress, const [ReadingSongs()]);
      expect(
        File(p.join(directory.path, 'source_Serata.txt')).existsSync(),
        isFalse,
      );
    });

    test('reads a PDF through its glyphs: numbers, authors, chords', () async {
      // Its pages are short enough to be looked at too; when that fails, what
      // is written is enough.
      when(() => scanner.readWords(any()))
          .thenThrow(const PageScanException(PageScanError.failed));
      final book = await read(
        file(
          'Libretto.pdf',
          File('test/fixtures/songbook.pdf').readAsBytesSync(),
        ),
      );
      expect(book.pageCount, 2);
      expect(await storage.contains(book.sourceFile!), isTrue);
      expect(progress.first, isA<ReadingStarted>());
      expect(progress, contains(const ReadingPages(page: 2, pageCount: 2)));
      expect(progress.last, const ReadingSongs());
      final songs = book.songs;
      expect(songs.map((s) => (s.number, s.title)), [
        ('1', 'Santo'),
        ('2', 'Alleluia pasquale'),
      ]);
      final santo = songs[0];
      expect(santo.artist, 'testo e musica: M. Frisina');
      expect(santo.body, startsWith('[Do]Santo, '));
      expect(santo.body, contains('[Sol]'));
      expect(santo.body, contains('[Lam]Dio'));
      expect(santo.body, contains('{c: Rit.}'));
      expect(santo.body, isNot(contains('\n1'))); // page number removed
      expect(santo.songKey, 'C');

      final alleluia = songs[1];
      expect(alleluia.body, contains('[Re]Alleluia'));
      expect(
        alleluia.body,
        contains('\nLa mia anima canta'),
      ); // lyrics, not chords
      expect(alleluia.pageStart, 2);

      await repository.discard(book);
      expect(await storage.contains(book.sourceFile!), isFalse);
    });

    test('reads a package made by the app', () async {
      const package = SongPackage(
        name: 'Messa',
        songs: [PackagedSong(title: 'Santo', body: '[Do]Santo')],
      );
      final book = await read(file('x.cantapp', await encodePackage(package)));
      expect((book.title, book.kind), ('Messa', ImportedKind.shared));
      expect(book.songs.single.title, 'Santo');
    });

    test('says why a file cannot be read', () async {
      await expectLater(
        read(file('foto.xyz', [1])),
        fails(ImportError.unsupported),
      );
      await expectLater(read(file('vuoto.txt', [])), fails(ImportError.noText));
      await expectLater(
        read(file('rotto.pdf', [1, 2, 3])),
        fails(ImportError.unreadable),
      );
      await expectLater(
        read(file('finto.cantapp', List.filled(64, 1))),
        fails(ImportError.unknownPackage),
      );
      expect(
        await (await storage.root()).list().toList(),
        isEmpty,
        reason: 'nothing is left behind',
      );
    });

    test('makes a songbook of the scanned pages', () async {
      final pdf = p.join(directory.path, 'scan.pdf');
      when(scanner.scan).thenAnswer((_) async => pdf);
      final source = await repository.scanPages(title: 'Scansione');
      expect(source?.name, 'Scansione.pdf');
      when(scanner.scan).thenAnswer((_) async => null);
      expect(await repository.scanPages(title: 'Scansione'), isNull);
    });

    test('throws $PagesException when the camera is denied', () async {
      when(scanner.scan)
          .thenThrow(const PageScanException(PageScanError.cameraDenied));
      await expectLater(
        repository.scanPages(title: 'Scansione'),
        throwsA(
          isA<PagesException>().having(
            (e) => e.error,
            'error',
            PagesError.cameraDenied,
          ),
        ),
      );
    });

    test('gives nothing when the user picks nothing', () async {
      expect(await repository.pickFiles(), isEmpty);
      expect(await repository.pickPhotos(title: 'Foto'), isNull);
    });
  });
}
