part of 'search_bloc.dart';

enum SearchStatus { initial, searching, success, failure }

final class SearchState extends Equatable {
  const new({this.status = SearchStatus.initial, this.songs = const []});

  final SearchStatus status;

  /// The songs found, the best first.
  final List<SongSummary> songs;

  @override
  List<Object> get props => [status, songs];
}
