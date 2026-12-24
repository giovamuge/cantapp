part of 'song_cubit.dart';

enum SongStatus { loading, success, notFound, deleted, failure }

final class SongState extends Equatable {
  const new({
    this.status = SongStatus.loading,
    this.song,
    this.document,
    this.prefersWords = false,
  });

  final SongStatus status;
  final Song? song;

  /// The words and chords of [song]. The same one as long as its text does not
  /// change, whatever key it is played in.
  final SongDocument? document;

  /// The user wants the words of a song that has sheet music.
  final bool prefersWords;

  /// Whether the song is to be shown as sheet music.
  bool get showsScore => !prefersWords && (song?.score.isNotEmpty ?? false);

  SongState copyWith({
    SongStatus? status,
    Song? song,
    SongDocument? document,
    bool? prefersWords,
  }) => SongState(
    status: status ?? this.status,
    song: song ?? this.song,
    document: document ?? this.document,
    prefersWords: prefersWords ?? this.prefersWords,
  );

  @override
  List<Object?> get props => [status, song, document, prefersWords];
}
