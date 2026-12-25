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

/// Lets the user say which categories a song is in, and make new ones.
Future<void> showCategoryPicker(BuildContext context, {required int songId}) =>
    showAppSheet<void>(
      context,
      title: context.l10n.categories,
      closeIcon: CupertinoIcons.checkmark,
      builder: (_) => BlocProvider(
        create: (context) => CategoriesCubit(
          libraryRepository: context.read<LibraryRepository>(),
          songId: songId,
        ),
        child: const _CategoryPicker(),
      ),
    );

class _CategoryPicker extends StatelessWidget {
  const new();

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<CategoriesCubit>();
    final name = await promptText(
      context,
      title: context.l10n.categoryNew,
      hint: context.l10n.categoryNewHint,
    );
    if (name != null) await cubit.add(name);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoriesCubit>();
    final CategoriesState(:categories, :chosen) = context
        .watch<CategoriesCubit>()
        .state;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        spacing: 16,
        children: [
          if (categories.isNotEmpty)
            CardGroup(
              children: [
                for (final category in categories)
                  CategoryRow(
                    key: ValueKey(category.id),
                    name: category.name,
                    chosen: chosen.contains(category.id),
                    onTap: () {
                      unawaited(HapticFeedback.selectionClick());
                      unawaited(cubit.toggle(category.id));
                    },
                  ),
              ],
            ),
          MainButton(
            label: context.l10n.categoryNew,
            onTap: () => _add(context),
          ),
        ],
      ),
    );
  }
}
