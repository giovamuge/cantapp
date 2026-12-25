part of 'song_editor_cubit.dart';

enum SongEditorStatus {
  loading,
  editing,
  notFound,
  saving,

  /// A song needs a title.
  titleMissing,
  saved,
  failure,
}

/// The song as it was loaded; what is typed stays in its fields.
final class SongEditorState extends Equatable {
  const new({
    this.status = SongEditorStatus.loading,
    this.title = '',
    this.artist = '',
    this.body = '',
    this.songbookId,
    this.songbooks = const [],
    this.originalPage,
    this.addedId,
  });

  final SongEditorStatus status;
  final String title;
  final String artist;

  /// ChordPro text.
  final String body;

  /// The songbook of the song, null when it is in none.
  final int? songbookId;

  /// Where a new song can go.
  final List<Songbook> songbooks;

  /// The page of the original the song was read from, if there is one.
  final int? originalPage;

  /// The new song, once saved.
  final int? addedId;

  bool get isReady => switch (status) {
    SongEditorStatus.loading || SongEditorStatus.notFound => false,
    _ => true,
  };

  SongEditorState copyWith({
    SongEditorStatus? status,
    int? Function()? songbookId,
    int? addedId,
  }) => SongEditorState(
    status: status ?? this.status,
    title: title,
    artist: artist,
    body: body,
    songbookId: songbookId == null ? this.songbookId : songbookId(),
    songbooks: songbooks,
    originalPage: originalPage,
    addedId: addedId ?? this.addedId,
  );

  @override
  List<Object?> get props => [
    status,
    title,
    artist,
    body,
    songbookId,
    songbooks,
    originalPage,
    addedId,
  ];
}
