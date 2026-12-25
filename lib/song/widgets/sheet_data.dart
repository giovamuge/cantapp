import 'package:library_repository/library_repository.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:song_format/song_format.dart';

/// What the sheet shows: a song, as the settings say to read it.
class SheetData {
  new({required this.song, required this.document, required Settings settings})
    : notation = settings.notation,
      showChords = settings.showChords && document.hasChords,
      shift = normalizeTranspose(song.transpose - song.capo),
      baseKey = Chord.tryParse(song.songKey ?? document.key ?? '');

  final Song song;
  final SongDocument document;
  final Notation notation;

  /// Whether there are chords, and the user wants to see them.
  final bool showChords;

  /// Chord shift as played: transpose minus capo.
  final int shift;

  /// Key as written.
  final Chord? baseKey;

  /// Key as it sounds, after transposition.
  Chord? get soundingKey => baseKey?.transpose(song.transpose);

  /// Distinct chords in order of appearance, as played.
  late final List<Chord> playedChords = List.unmodifiable({
    for (final chord in document.chords) chord.transpose(shift),
  });

  bool get preferFlats {
    final key = baseKey;
    return key != null &&
        Chord.preferFlatsFor((key.root + shift) % 12, minor: key.isMinor);
  }

  /// A key in the user's notation.
  String formatKey(Chord key) => key.format(
    notation,
    preferFlats: Chord.preferFlatsFor(key.root, minor: key.isMinor),
  );
}
