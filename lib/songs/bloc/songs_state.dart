part of 'songs_bloc.dart';

enum SongsStatus { loading, success, failure }

final class SongsState extends Equatable {
  const new({
    this.status = SongsStatus.loading,
    this.songs = const [],
    this.query = '',
    this.favoritesOnly = false,
    this.category,
  });

  final SongsStatus status;
  final List<SongSummary> songs;
  final String query;
  final bool favoritesOnly;

  /// The one chosen, null for the songs of all.
  final Category? category;

  /// The songs with those of the same title together, where the first is.
  List<List<SongSummary>> get titles {
    final titles = <String, List<SongSummary>>{};
    for (final song in songs) {
      (titles[song.titleKey] ??= []).add(song);
    }
    return titles.values.toList();
  }

  bool get isFiltered =>
      favoritesOnly || category != null || query.trim().isNotEmpty;

  /// Nothing to search or filter until something is imported.
  bool get libraryIsEmpty =>
      status == SongsStatus.success && songs.isEmpty && !isFiltered;

  SongsState copyWith({
    SongsStatus? status,
    List<SongSummary>? songs,
    String? query,
    bool? favoritesOnly,
    Category? Function()? category,
  }) => SongsState(
    status: status ?? this.status,
    songs: songs ?? this.songs,
    query: query ?? this.query,
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    category: category == null ? this.category : category(),
  );

  @override
  List<Object?> get props => [status, songs, query, favoritesOnly, category];
}
