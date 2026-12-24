/// The `.cantapp` exchange format: songs extracted by the app, packaged so
/// that only Cantapp can open them.
///
/// Layout: `CNTP` magic, format version byte, 12-byte nonce, AES-256-GCM
/// ciphertext of gzipped JSON, 16-byte MAC. Original files (PDF, scans) are
/// never included: only the text the user has in the library.
///
/// The key ships with the app, so this keeps content out of other apps and
/// detects tampering; it is not DRM against a determined reverse engineer.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:song_package/src/package_key.dart';

/// Extension of the files, without the dot.
const songPackageExtension = 'cantapp';
const _magic = [0x43, 0x4E, 0x54, 0x50]; // CNTP
const _version = 1;
const _nonceLength = 12;
const _macLength = 16;

final _key = SecretKey(packageKey);

final _aes = AesGcm.with256bits();

/// Songs that travel together, under one [name].
class SongPackage {
  const new({required this.name, required this.songs});
  final String name;
  final List<PackagedSong> songs;
}

/// A song as it travels: the text, never the original page.
class PackagedSong {
  const new({
    required this.title,
    required this.body,
    this.artist,
    this.number,
    this.songKey,
  });

  final String title;

  /// ChordPro source.
  final String body;
  final String? artist;
  final String? number;
  final String? songKey;
}

/// Why a file cannot be opened as a package.
enum SongPackageError {
  /// Not a file made by Cantapp.
  unknownFormat,

  /// Made by a more recent version of the app.
  newerVersion,

  /// Changed or damaged after it was made.
  damaged,

  /// Bigger than any real package.
  tooLarge,
}

class SongPackageException implements Exception {
  const new(this.error);

  final SongPackageError error;

  @override
  String toString() => 'SongPackageException: ${error.name}';
}

/// Seals [package] into the bytes of a `.cantapp` file.
Future<Uint8List> encodePackage(SongPackage package) async {
  final json = jsonEncode({
    'name': package.name,
    'songs': [
      for (final s in package.songs)
        {
          'title': s.title,
          'body': s.body,
          if (s.artist != null) 'artist': s.artist,
          if (s.number != null) 'number': s.number,
          if (s.songKey != null) 'key': s.songKey,
        },
    ],
  });
  final clear = gzip.encode(utf8.encode(json));
  final box = await _aes.encrypt(
    clear,
    secretKey: _key,
    nonce: _aes.newNonce(),
  );
  return Uint8List.fromList([
    ..._magic,
    _version,
    ...box.nonce,
    ...box.cipherText,
    ...box.mac.bytes,
  ]);
}

/// Opens a `.cantapp` file.
///
/// Throws a [SongPackageException] when the file is not a valid package.
Future<SongPackage> decodePackage(Uint8List bytes) async {
  const header = 4 + 1 + _nonceLength;
  if (bytes.length < header + _macLength || !_startsWithMagic(bytes)) {
    throw const SongPackageException(SongPackageError.unknownFormat);
  }
  if (bytes[4] != _version) {
    throw const SongPackageException(SongPackageError.newerVersion);
  }
  final box = SecretBox(
    bytes.sublist(header, bytes.length - _macLength),
    nonce: bytes.sublist(5, header),
    mac: Mac(bytes.sublist(bytes.length - _macLength)),
  );
  final List<int> clear;
  try {
    clear = await _aes.decrypt(box, secretKey: _key);
  } on SecretBoxAuthenticationError {
    throw const SongPackageException(SongPackageError.damaged);
  }
  try {
    return _fromJson(
      jsonDecode(utf8.decode(_gunzipBounded(clear))) as Map<String, dynamic>,
    );
  } on SongPackageException {
    rethrow;
  } on Object catch (_) {
    throw const SongPackageException(SongPackageError.damaged);
  }
}

/// Decompresses with a size cap, so a crafted file cannot exhaust memory.
List<int> _gunzipBounded(List<int> data, {int maxBytes = 32 << 20}) {
  final out = BytesBuilder(copy: false);
  gzip.decoder.startChunkedConversion(_CappedSink(out, maxBytes))
    ..add(data)
    ..close();
  return out.takeBytes();
}

class _CappedSink implements Sink<List<int>> {
  new(this._out, this._max);
  final BytesBuilder _out;
  final int _max;

  @override
  void add(List<int> chunk) {
    if (_out.length + chunk.length > _max) {
      throw const SongPackageException(SongPackageError.tooLarge);
    }
    _out.add(chunk);
  }

  @override
  void close() {}
}

SongPackage _fromJson(Map<String, dynamic> map) {
  final songs = (map['songs'] as List? ?? const [])
      .cast<Map<String, dynamic>>();
  return SongPackage(
    name: (map['name'] as String?)?.trim() ?? '',
    songs: [
      for (final s in songs)
        if (s['title'] is String && s['body'] is String)
          PackagedSong(
            title: s['title'] as String,
            body: s['body'] as String,
            artist: s['artist'] as String?,
            number: s['number'] as String?,
            songKey: s['key'] as String?,
          ),
    ],
  );
}

bool _startsWithMagic(Uint8List b) {
  for (var i = 0; i < _magic.length; i++) {
    if (b[i] != _magic[i]) return false;
  }
  return true;
}
