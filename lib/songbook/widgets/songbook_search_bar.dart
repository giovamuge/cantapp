import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songbook/cubit/songbook_cubit.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Looks for a song by its number or by its words.
class SongbookSearchBar extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SongbookCubit>();
    final search = context.select<SongbookCubit, SongbookSearch>(
      (cubit) => cubit.state.search,
    );
    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.short),
      child: search == SongbookSearch.off
          ? SongbookSearchButtons(onSearch: cubit.setSearch)
          : Row(
              key: const ValueKey(#searching),
              children: [
                Expanded(child: _SearchField(search: search)),
                const SizedBox(width: 12),
                GlassButton(
                  icon: CupertinoIcons.xmark,
                  label: context.l10n.songbookSearchClose,
                  onTap: () => cubit.setSearch(SongbookSearch.off),
                ),
              ],
            ),
    );
  }
}

/// The two ways to look for a song. Without [onSearch] they are only seen
/// leaving with the page.
class SongbookSearchButtons extends StatelessWidget {
  const new({required this.onSearch, super.key});

  final ValueChanged<SongbookSearch>? onSearch;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      GlassButton(
        icon: CupertinoIcons.number,
        label: context.l10n.songbookGoToNumber,
        onTap: () => onSearch?.call(SongbookSearch.number),
      ),
      GlassButton(
        icon: CupertinoIcons.search,
        label: context.l10n.songbookSearch,
        onTap: () => onSearch?.call(SongbookSearch.text),
      ),
    ],
  );
}

class _SearchField extends StatelessWidget {
  const new({required this.search});

  final SongbookSearch search;

  @override
  Widget build(BuildContext context) {
    final byNumber = search == SongbookSearch.number;
    final secondary = context.colors.secondary;
    return GlassSurface(
      child: SizedBox(
        height: GlassButton.size,
        child: TextField(
          autofocus: true,
          keyboardType: byNumber ? TextInputType.number : TextInputType.text,
          textInputAction: TextInputAction.search,
          onChanged: context.read<SongbookCubit>().setQuery,
          style: AppText.body,
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            border: InputBorder.none,
            isCollapsed: true,
            prefixIcon: Icon(
              byNumber ? CupertinoIcons.number : CupertinoIcons.search,
              size: 20,
              color: secondary,
            ),
            hintText: byNumber
                ? context.l10n.songbookNumberHint
                : context.l10n.songbookSearchHint,
            hintStyle: AppText.body.copyWith(color: secondary),
          ),
        ),
      ),
    );
  }
}
