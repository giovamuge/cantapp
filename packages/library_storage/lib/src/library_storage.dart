import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

/// Finds a directory of the system, such as the app's support directory.
typedef DirectoryLocator = Future<Directory> Function();

/// Original files (PDFs, scans) live in the app's private support directory:
/// not visible to the user's file browser, not backed up as documents, never
/// shared. Paths stored in the database are relative to [root].
class LibraryStorage {
  new({required this._support, required this._temporary});

  final DirectoryLocator _support;
  final DirectoryLocator _temporary;
  Directory? _root;

  Future<Directory> root() async {
    if (_root case final dir?) return dir;
    final support = await _support();
    final dir = Directory(p.join(support.path, 'library'));
    await dir.create(recursive: true);
    return _root = dir;
  }

  Future<String> resolve(String relative) async =>
      p.join((await root()).path, relative);

  /// Copies a picked file in, streaming so large PDFs don't sit in memory.
  Future<String> store(Stream<List<int>> bytes, String originalName) async {
    final ext = p.extension(originalName).toLowerCase();
    final time = DateTime.now().microsecondsSinceEpoch;
    final name = '${time}_${Random().nextInt(1 << 32)}$ext';
    final file = File(p.join((await root()).path, name));
    final sink = file.openWrite();
    try {
      await sink.addStream(bytes);
    } finally {
      await sink.close();
    }
    return name;
  }

  /// Whether a stored file is still there.
  Future<bool> contains(String relative) async =>
      File(await resolve(relative)).existsSync();

  /// Deletes a stored file, if it is there.
  Future<void> delete(String relative) async {
    final file = File(await resolve(relative));
    if (file.existsSync()) await file.delete();
  }

  Future<Directory> temp() async {
    final dir = Directory(p.join((await _temporary()).path, 'cantapp'));
    await dir.create(recursive: true);
    return dir;
  }

  /// Writes a file to hand over to the system and returns its path.
  Future<String> writeTemporary(String name, List<int> bytes) async {
    final file = File(p.join((await temp()).path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}
