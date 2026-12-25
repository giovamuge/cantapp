part of 'search_bloc.dart';

sealed class SearchEvent extends Equatable {
  const new();
}

final class SearchQueryChanged extends SearchEvent {
  const new(this.query);

  final String query;

  @override
  List<Object> get props => [query];
}
