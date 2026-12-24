import 'dart:io';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';

/// A file to import: chosen by the user, or made by the app from scans and
/// photos and then deleted once it is in the library.
class ImportSource extends Equatable {
  /// A file the user chose.
  new picked(PlatformFile file)
    : id = _nextId++,
      name = file.name,
      length = file.length,
      bytes = file.readAsBytes,
      stream = file.readAsByteStream,
      discard = _keep;

  /// A copy the app made at [path].
  new temporary(String path, {required this.name})
    : id = _nextId++,
      length = File(path).length,
      bytes = File(path).readAsBytes,
      stream = File(path).openRead,
      discard = (() async {
        final file = File(path);
        if (file.existsSync()) await file.delete();
      });

  static var _nextId = 0;

  /// Tells apart two imports of the same file.
  final int id;
  final String name;
  final Future<int?> Function() length;
  final Future<Uint8List> Function() bytes;
  final Stream<List<int>> Function() stream;

  /// Deletes the copy, when the file is one.
  final Future<void> Function() discard;

  static Future<void> _keep() async {}

  @override
  List<Object> get props => [id];
}
