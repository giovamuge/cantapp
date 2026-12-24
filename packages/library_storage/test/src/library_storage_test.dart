import 'dart:io';

import 'package:library_storage/library_storage.dart';
import 'package:test/test.dart';

void main() {
  group(LibraryStorage, () {
    late Directory directory;
    late LibraryStorage storage;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('library_storage');
      storage = LibraryStorage(
        support: () async => directory,
        temporary: () async => directory,
      );
    });

    tearDown(() => directory.delete(recursive: true));

    test('keeps a file under a name of its own until deleted', () async {
      final file = await storage.store(Stream.value([1, 2, 3]), 'Canti.PDF');
      expect(file, isNot(contains('Canti')));
      expect(file, endsWith('.pdf'));
      expect(await storage.contains(file), isTrue);
      expect(File(await storage.resolve(file)).readAsBytesSync(), [1, 2, 3]);
      await storage.delete(file);
      await storage.delete(file); // Already gone: nothing to do.
      expect(await storage.contains(file), isFalse);
    });

    test('writes temporary files by name', () async {
      final path = await storage.writeTemporary('a.txt', [65]);
      expect(File(path).readAsStringSync(), 'A');
    });
  });
}
