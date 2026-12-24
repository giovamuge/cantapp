part of 'categories_cubit.dart';

final class CategoriesState extends Equatable {
  const new({this.categories = const [], this.chosen = const {}});

  final List<Category> categories;

  /// The ids of those the song is in.
  final Set<int> chosen;

  CategoriesState copyWith({List<Category>? categories, Set<int>? chosen}) =>
      CategoriesState(
        categories: categories ?? this.categories,
        chosen: chosen ?? this.chosen,
      );

  @override
  List<Object> get props => [categories, chosen];
}
