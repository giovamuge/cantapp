import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

part 'categories_state.dart';

/// The categories, and which of them a song is in.
class CategoriesCubit extends Cubit<CategoriesState> {
  /// Without a [songId] only the categories are known.
  new({required this._libraryRepository, this.songId})
    : super(const CategoriesState()) {
    _categories = _libraryRepository.watchCategories().listen(
      (categories) => emit(state.copyWith(categories: categories)),
      onError: addError,
    );
    if (songId case final id?) {
      _chosen = _libraryRepository
          .watchCategoriesOf(id)
          .listen(
            (chosen) => emit(state.copyWith(chosen: chosen)),
            onError: addError,
          );
    }
  }

  final int? songId;
  final LibraryRepository _libraryRepository;
  late final StreamSubscription<List<Category>> _categories;
  StreamSubscription<Set<int>>? _chosen;

  /// Puts the song in a category, or takes it out.
  Future<void> toggle(int categoryId) => _try(
    () => _libraryRepository.setCategory(
      categoryId,
      songId!,
      contains: !state.chosen.contains(categoryId),
    ),
  );

  /// Makes a category and puts the song in it.
  Future<void> add(String name) => _try(() async {
    final id = await _libraryRepository.addCategory(name);
    await _libraryRepository.setCategory(id, songId!, contains: true);
  });

  /// The id it has now: of another one, when they became one.
  Future<int?> rename(int id, String name) =>
      _try(() => _libraryRepository.renameCategory(id, name));

  Future<void> delete(int id) =>
      _try(() => _libraryRepository.deleteCategory(id));

  Future<T?> _try<T>(Future<T> Function() change) async {
    try {
      return await change();
    } on Exception catch (error, stackTrace) {
      if (!isClosed) addError(error, stackTrace);
      return null;
    }
  }

  @override
  Future<void> close() async {
    await _categories.cancel();
    await _chosen?.cancel();
    await super.close();
  }
}
