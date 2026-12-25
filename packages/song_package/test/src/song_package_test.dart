import 'dart:typed_data';

import 'package:song_package/song_package.dart';
import 'package:test/test.dart';

void main() {
  group('song package', () {
    const package = SongPackage(
      name: 'Messa',
      songs: [PackagedSong(title: 'Santo', body: '[Do]Santo', songKey: 'C')],
    );

    test('round trip', () async {
      final decoded = await decodePackage(await encodePackage(package));
      expect(decoded.name, 'Messa');
      expect(decoded.songs.single.body, '[Do]Santo');
      expect(decoded.songs.single.songKey, 'C');
    });

    test(
      'content is not readable outside the app and tampering is detected',
      () async {
        final bytes = await encodePackage(package);
        expect(String.fromCharCodes(bytes).contains('Santo'), isFalse);
        bytes[bytes.length - 20] ^= 0xFF;
        expect(
          () => decodePackage(bytes),
          throwsA(isA<SongPackageException>()),
        );
      },
    );

    test('rejects other files', () {
      expect(
        () => decodePackage(
          Uint8List.fromList('%PDF-1.7 hello world....'.codeUnits),
        ),
        throwsA(isA<SongPackageException>()),
      );
    });
  });
}
