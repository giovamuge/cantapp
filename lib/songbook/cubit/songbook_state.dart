part of 'songbook_cubit.dart';

enum SongbookStatus { loading, success, deleted, failure }

/// How the user looks for a song in the index.
enum SongbookSearch { off, number, text }

final class SongbookState extends Equatable {
  const new({
    this.status = SongbookStatus.loading,
    this.songbook,
    this.songs = const [],
    this.search = SongbookSearch.off,
    this.query = '',
  });

  final SongbookStatus status;
  final Songbook? songbook;
  final List<SongSummary> songs;
  final SongbookSearch search;
  final String query;

  /// The songs that match the search, all of them when there is none.
  List<SongSummary> get matching {
    final words = query.trim().toLowerCase();
    if (words.isEmpty) return songs;
    bool has(String? text) => text?.toLowerCase().contains(words) ?? false;
    return [
      for (final song in songs)
        if (search == SongbookSearch.number
            ? song.number?.toLowerCase().startsWith(words) ?? false
            : has(song.title) || has(song.firstLine))
          song,
    ];
  }

  SongbookState copyWith({
    SongbookStatus? status,
    Songbook? songbook,
    List<SongSummary>? songs,
    SongbookSearch? search,
    String? query,
  }) => SongbookState(
    status: status ?? this.status,
    songbook: songbook ?? this.songbook,
    songs: songs ?? this.songs,
    search: search ?? this.search,
    query: query ?? this.query,
  );

  @override
  List<Object?> get props => [status, songbook, songs, search, query];
}
