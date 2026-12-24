import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songbook/widgets/songbook_actions.dart';
import 'package:cantapp/songbooks/cubit/songbooks_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Notebooks side by side, as many as fit.
class BookShelf extends StatelessWidget {
  const new({required this.books, super.key});

  final List<Songbook> books;

  static const double _gap = Space.xl;
  static const _maxCover = 210.0;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: Space.page),
    sliver: SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final columns = ((width + _gap) / (_maxCover + _gap)).ceil().clamp(
          2,
          8,
        );
        final cover = (width - _gap * (columns - 1)) / columns;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: _gap,
            mainAxisSpacing: _gap,
            mainAxisExtent:
                cover / NotebookCover.aspectRatio + NotebookCover.ribbon,
          ),
          itemCount: books.length,
          itemBuilder: (context, i) =>
              _ShelfBook(key: ValueKey(books[i].id), book: books[i]),
        );
      },
    ),
  );
}

/// A notebook in its place; the place stays empty while it is open or raised
/// over its menu.
class _ShelfBook extends StatefulWidget {
  const new({super.key, required this.book});
  final Songbook book;

  @override
  State<_ShelfBook> createState() => _ShelfBookState();
}

class _ShelfBookState extends State<_ShelfBook> {
  int get _id => widget.book.id;

  /// Long enough not to come up by mistake.
  static const _holdTime = Duration(seconds: 1);

  /// Over the shelf, with its menu.
  bool _raised = false;

  @override
  void initState() {
    super.initState();
    BookOpening.places[_id] = _place;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    BookOpening.prepare(context);
  }

  @override
  void dispose() {
    if (BookOpening.places[_id] == _place) BookOpening.places.remove(_id);
    super.dispose();
  }

  void _open() => context.go(
    '/books/$_id',
    extra: BookOpening(
      songbookId: _id,
      title: widget.book.title,
      songsLabel: context.l10n.songCount(widget.book.songCount),
      from: _place(),
    ),
  );

  void _showMenu() {
    final from = _place();
    if (from == null) return;
    final cubit = context.read<SongbooksCubit>();
    setState(() => _raised = true);
    unawaited(
      showSubjectMenu(
        context,
        from: from,
        pressedScale: BookOpening.pressedScale,
        subject: _cover(),
        actions: songbookActions(
          context,
          widget.book,
          onRename: (title) => cubit.rename(_id, title),
          onDelete: () => cubit.delete(_id),
        ),
        onClosed: () {
          if (mounted && _raised) setState(() => _raised = false);
        },
      ),
    );
  }

  Widget _cover() => NotebookCover(
    songbookId: _id,
    title: widget.book.title,
    songsLabel: context.l10n.songCount(widget.book.songCount),
  );

  Rect? _place() {
    if (!mounted) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final width = box.size.width;
    return box.localToGlobal(Offset.zero) &
        Size(width, width / NotebookCover.aspectRatio);
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final songsLabel = context.l10n.songCount(book.songCount);
    final cover = Pressable(
      label: '${book.title}, $songsLabel',
      scale: BookOpening.pressedScale,
      dim: false,
      waitForPress: true,
      onTap: _open,
      onLongPress: _showMenu,
      holdTime: _holdTime,
      child: Align(alignment: Alignment.topCenter, child: _cover()),
    );
    return ValueListenableBuilder(
      valueListenable: BookOpening.away,
      child: cover,
      builder: (_, away, child) => Visibility(
        visible: away != _id && !_raised,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: child!,
      ),
    );
  }
}
