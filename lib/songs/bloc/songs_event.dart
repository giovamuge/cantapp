part of 'songs_bloc.dart';

sealed class SongsEvent extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

/// Follow the songs that match the filters.
final class SongsSubscriptionRequested extends SongsEvent {
  const new();
}

final class SongsQueryChanged extends SongsEvent {
  const new(this.query);

  final String query;

  @override
  List<Object> get props => [query];
}

/// Only the songs of a category; null for all of them.
final class SongsCategoryChanged extends SongsEvent {
  const new(this.category);

  final Category? category;

  @override
  List<Object> get props => [?category];
}

final class SongsFavoritesFilterToggled extends SongsEvent {
  const new();
}
