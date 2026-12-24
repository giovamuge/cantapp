import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:import_repository/src/import_exception.dart';
import 'package:import_repository/src/models/models.dart';
import 'package:import_repository/src/song_splitter.dart';
import 'package:library_storage/library_storage.dart';
import 'package:opened_files/opened_files.dart';
import 'package:page_scanner/page_scanner.dart';
import 'package:path/path.dart' as p;
import 'package:song_package/song_package.dart';
import 'package:songbook_reader/songbook_reader.dart';

/// Opens the system's file picker: `FilePicker.pickFiles`.
typedef PickFiles = Future<List<PlatformFile>> Function({
  FileType type,
  List<String>? allowedExtensions,
});

const _pdfExtensions = ['pdf'];
const _imageExtensions = ['jpg', 'jpeg', 'png', 'heic', 'webp'];
const _textExtensions = ['txt', 'cho', 'chopro', 'chordpro', 'crd', 'pro'];

/// Shared packages are text only; anything bigger is not one of ours.
const int _maxPackageBytes = 20 << 20;

// Outside the class: a closure made in there would carry it, storage and all,
// to the isolate, which refuses it.
Future<List<SongDraft>> _splitText(String text, String title) =>
    Isolate.run(() => splitText(text, fallbackTitle: title));

Future<List<SongDraft>> _splitLines(ExtractedText text, String title) =>
    Isolate.run(
      () => splitLines(text.lines, fallbackTitle: title, scores: text.scores),
    );

/// Turns files, photos and scanned pages into songbooks.
class ImportRepository {
  const new({
    required this._storage,
    required this._scanner,
    required this._reader,
    required this._pickFiles,
    required this._openedFiles,
  });

  final LibraryStorage _storage;
  final PageScanner _scanner;
  final SongbookReader _reader;
  final PickFiles _pickFiles;
  final OpenedFiles _openedFiles;

  /// The files the user opens with the app: received from someone, or touched
  /// in another app.
  Stream<ImportSource> get received => _openedFiles.paths.map(
    (path) => ImportSource.temporary(path, name: p.basename(path)),
  );

  /// Whether this device has a camera that scans documents.
  Future<bool> canScan() => _scanner.isSupported();

  /// Asks the user for files; empty when they change their mind.
  Future<List<ImportSource>> pickFiles() async {
    final files = await _pickFiles(
      type: FileType.custom,
      allowedExtensions: const [
        ..._pdfExtensions,
        ..._imageExtensions,
        ..._textExtensions,
        songPackageExtension,
      ],
    );
    return [for (final file in files) ImportSource.picked(file)];
  }

  /// Asks the user for photos and makes them the pages of one songbook
  /// called [title]. Null when they change their mind.
  ///
  /// Throws a [PagesException] when the pages cannot be made.
  Future<ImportSource?> pickPhotos({required String title}) async {
    final photos = await _pickFiles(type: FileType.image);
    if (photos.isEmpty) return null;
    final folder = await (await _storage.temp()).createTemp('photos');
    try {
      final paths = <String>[];
      for (final (i, photo) in photos.indexed) {
        final file = File(p.join(folder.path, '$i${p.extension(photo.name)}'));
        await photo.readAsByteStream().cast<List<int>>().pipe(file.openWrite());
        paths.add(file.path);
      }
      return await _pages(() => _scanner.photosToPdf(paths), title);
    } finally {
      await folder.delete(recursive: true);
    }
  }

  /// Opens the document camera: the scanned pages become one songbook called
  /// [title]. Null when the user changes their mind.
  ///
  /// Throws a [PagesException] when the camera cannot be used.
  Future<ImportSource?> scanPages({required String title}) =>
      _pages(_scanner.scan, title);

  Future<ImportSource?> _pages(
    Future<String?> Function() make,
    String title,
  ) async {
    try {
      final pdf = await make();
      return pdf == null
          ? null
          : ImportSource.temporary(pdf, name: '$title.pdf');
    } on PageScanException catch (e, stackTrace) {
      Error.throwWithStackTrace(
        PagesException(switch (e.error) {
          PageScanError.cameraDenied => PagesError.cameraDenied,
          PageScanError.failed => PagesError.failed,
        }),
        stackTrace,
      );
    }
  }

  /// Reads a file and recognizes its songs. The original of PDFs and images
  /// is copied to the private storage: see [discard].
  ///
  /// Throws an [ImportException] when there is nothing to make a songbook of.
  Future<ImportedSongbook> read(
    ImportSource source, {
    required void Function(ReadingProgress progress) onProgress,
  }) async {
    try {
      return await _read(source, onProgress);
    } on ImportException {
      rethrow;
    } on SongPackageException catch (e, stackTrace) {
      Error.throwWithStackTrace(
        ImportException(switch (e.error) {
          SongPackageError.unknownFormat => ImportError.unknownPackage,
          SongPackageError.newerVersion => ImportError.newerVersion,
          SongPackageError.damaged => ImportError.damagedPackage,
          SongPackageError.tooLarge => ImportError.tooLarge,
        }),
        stackTrace,
      );
    } on Object catch (_, stackTrace) {
      Error.throwWithStackTrace(
        const ImportException(ImportError.unreadable),
        stackTrace,
      );
    } finally {
      await source.discard();
    }
  }

  /// Deletes the original of a songbook that did not reach the library.
  Future<void> discard(ImportedSongbook songbook) async {
    if (songbook.sourceFile case final file?) await _storage.delete(file);
  }

  Future<ImportedSongbook> _read(
    ImportSource source,
    void Function(ReadingProgress) onProgress,
  ) async {
    final extension = p
        .extension(source.name)
        .replaceFirst('.', '')
        .toLowerCase();
    final title = p.basenameWithoutExtension(source.name);
    if (extension == songPackageExtension) return await _readPackage(source);
    if (_textExtensions.contains(extension)) {
      final text = _decodeText(await source.bytes());
      onProgress(const ReadingSongs());
      final songs = _found(await _splitText(text, title));
      return ImportedSongbook(
        title: title,
        kind: ImportedKind.text,
        songs: songs,
        pageCount: 1,
      );
    }
    final isPdf = _pdfExtensions.contains(extension);
    if (!isPdf && !_imageExtensions.contains(extension)) {
      throw const ImportException(ImportError.unsupported);
    }

    final stored = await _storage.store(source.stream(), source.name);
    try {
      final path = await _storage.resolve(stored);
      onProgress(ReadingStarted(path));
      final text = isPdf
          ? await _reader.readPdf(
              path,
              onPage: (page, total) =>
                  onProgress(ReadingPages(page: page, pageCount: total)),
              tempDir: (await _storage.temp()).path,
            )
          : await _reader.readImage(path);
      onProgress(const ReadingSongs());
      return ImportedSongbook(
        title: title,
        kind: isPdf ? ImportedKind.pdf : ImportedKind.image,
        songs: _found(await _splitLines(text, title)),
        sourceFile: stored,
        pageCount: text.pageCount,
      );
    } on Object {
      await _storage.delete(stored);
      rethrow;
    }
  }

  Future<ImportedSongbook> _readPackage(ImportSource source) async {
    final size = await source.length();
    if (size != null && size > _maxPackageBytes) {
      throw const ImportException(ImportError.tooLarge);
    }
    final package = await decodePackage(await source.bytes());
    if (package.songs.isEmpty) {
      throw const ImportException(ImportError.emptyPackage);
    }
    return ImportedSongbook(
      title: package.name,
      kind: ImportedKind.shared,
      songs: [
        for (final s in package.songs)
          SongDraft(
            title: s.title,
            body: s.body,
            artist: s.artist,
            number: s.number,
            songKey: s.songKey,
          ),
      ],
    );
  }

  static List<SongDraft> _found(List<SongDraft> songs) =>
      songs.isEmpty ? throw const ImportException(ImportError.noText) : songs;

  static String _decodeText(List<int> bytes) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return latin1.decode(bytes); // Older songbooks saved on Windows.
    }
  }
}
