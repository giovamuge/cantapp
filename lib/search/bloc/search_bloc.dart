import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';
import 'package:stream_transform/stream_transform.dart';

part 'search_event.dart';
part 'search_state.dart';

/// Searches the songs while the user types; only the last search goes on.
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  new({required this._libraryRepository, this.favoritesOnly = false})
    : super(const SearchState()) {
    on<SearchQueryChanged>(
      _onQueryChanged,
      transformer: (events, mapper) => restartable<SearchQueryChanged>().call(
        events.debounce(typingPause),
        mapper,
      ),
    );
  }

  static const typingPause = Duration(milliseconds: 120);

  final LibraryRepository _libraryRepository;
  final bool favoritesOnly;

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.trim().isEmpty) return emit(const SearchState());
    // What was found stays until there is something else to show.
    if (state.status != SearchStatus.success) {
      emit(const SearchState(status: SearchStatus.searching));
    }
    await emit.forEach(
      _libraryRepository.watchSongs(
        query: event.query,
        favoritesOnly: favoritesOnly,
      ),
      onData: (songs) =>
          SearchState(status: SearchStatus.success, songs: songs),
      onError: (error, stackTrace) {
        addError(error, stackTrace);
        return const SearchState(status: SearchStatus.failure);
      },
    );
  }
}
