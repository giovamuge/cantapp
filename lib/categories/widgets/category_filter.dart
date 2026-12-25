import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/categories/cubit/categories_cubit.dart';
import 'package:cantapp/categories/widgets/category_row.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user choose which songs to see: those of a category or, with a
/// null one, all. Null when they changed their mind.
Future<({Category? category})?> showCategoryFilter(
  BuildContext context, {
  required Category? current,
}) => showAppSheet<({Category? category})>(
  context,
  title: context.l10n.categories,
  builder: (_) => BlocProvider(
    create: (context) =>
        CategoriesCubit(libraryRepository: context.read<LibraryRepository>()),
    child: _CategoryFilter(current: current),
  ),
);

class _CategoryFilter extends StatelessWidget {
  const new({required this.current});

  final Category? current;

  void _choose(BuildContext context, Category? category) {
    unawaited(HapticFeedback.selectionClick());
    Navigator.pop(context, (category: category));
  }

  Future<void> _rename(BuildContext context, Category category) async {
    final cubit = context.read<CategoriesCubit>();
    final name = await promptText(
      context,
      title: context.l10n.categoryRename,
      initial: category.name,
    );
    if (name == null) return;
    final id = await cubit.rename(category.id, name);
    // The page behind is called after it.
    if (id != null && category.id == current?.id && context.mounted) {
      _choose(context, Category(id: id, name: name));
    }
  }

  Future<void> _delete(BuildContext context, Category category) async {
    final cubit = context.read<CategoriesCubit>();
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deleteQuestion(category.name),
      message: context.l10n.categoryDeleteMessage,
    );
    if (!confirmed) return;
    await cubit.delete(category.id);
    // What was shown is no more: all the songs come back.
    if (category.id == current?.id && context.mounted) _choose(context, null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categories = context.select<CategoriesCubit, List<Category>>(
      (cubit) => cubit.state.categories,
    );
    if (categories.isEmpty) {
      return EmptyState(
        icon: CupertinoIcons.tag,
        title: l10n.categoriesEmptyTitle,
        message: l10n.categoriesEmptyMessage,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CardGroup(
        children: [
          CategoryRow(
            name: l10n.categoriesAll,
            chosen: current == null,
            onTap: () => _choose(context, null),
          ),
          for (final category in categories)
            CategoryRow(
              key: ValueKey(category.id),
              name: category.name,
              count: category.songCount,
              chosen: category.id == current?.id,
              onTap: () => _choose(context, category),
              actions: [
                MenuAction(
                  l10n.rename,
                  CupertinoIcons.pencil,
                  () => _rename(context, category),
                ),
                MenuAction(
                  l10n.delete,
                  CupertinoIcons.trash,
                  () => _delete(context, category),
                  destructive: true,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
