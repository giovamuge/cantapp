import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';
import 'package:stream_transform/stream_transform.dart';

part 'songs_event.dart';
part 'songs_state.dart';

/// Waits for the typing to pause; only the last search goes on.
EventTransformer<E> _afterTyping<E>() =>
    (events, mapper) =>
        restartable<E>().call(events.debounce(SongsBloc.typingPause), mapper);

/// The songs of the library, searched and filtered.
class SongsBloc extends Bloc<SongsEvent, SongsState> {
  new({required this._libraryRepository}) : super(const SongsState()) {
    on<SongsSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<SongsQueryChanged>(_onQueryChanged, transformer: _afterTyping());
    on<SongsFavoritesFilterToggled>(_onFavoritesFilterToggled);
    on<SongsCategoryChanged>(_onCategoryChanged);
  }

  static const typingPause = Duration(milliseconds: 150);

  final LibraryRepository _libraryRepository;

  Future<void> _onSubscriptionRequested(
    SongsSubscriptionRequested event,
    Emitter<SongsState> emit,
  ) => emit.forEach(
    _libraryRepository.watchSongs(
      query: state.query,
      favoritesOnly: state.favoritesOnly,
      categoryId: state.category?.id,
    ),
    onData: (songs) =>
        state.copyWith(status: SongsStatus.success, songs: songs),
    onError: (error, stackTrace) {
      addError(error, stackTrace);
      return state.copyWith(status: SongsStatus.failure);
    },
  );

  void _onQueryChanged(SongsQueryChanged event, Emitter<SongsState> emit) {
    if (event.query == state.query) return;
    emit(state.copyWith(query: event.query));
    add(const SongsSubscriptionRequested());
  }

  void _onCategoryChanged(
    SongsCategoryChanged event,
    Emitter<SongsState> emit,
  ) {
    emit(state.copyWith(category: () => event.category));
    add(const SongsSubscriptionRequested());
  }

  void _onFavoritesFilterToggled(
    SongsFavoritesFilterToggled event,
    Emitter<SongsState> emit,
  ) {
    emit(state.copyWith(favoritesOnly: !state.favoritesOnly));
    add(const SongsSubscriptionRequested());
  }
}
