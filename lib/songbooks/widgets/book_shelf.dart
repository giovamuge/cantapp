import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songbook/widgets/songbook_actions.dart';
import 'package:cantapp/songbooks/cubit/songbooks_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Notebooks side by side, as many as fit. One that is deleted goes away
/// before the eyes, and the others move up to take its place.
class BookShelf extends StatefulWidget {
  const new({required this.books, required this.empty, super.key});

  final List<Songbook> books;

  /// A sliver, for when there are none.
  final Widget empty;

  @override
  State<BookShelf> createState() => _BookShelfState();
}

class _BookShelfState extends State<BookShelf>
    with SingleTickerProviderStateMixin {
  static const double _gap = Space.xl;
  static const _maxCover = 210.0;

  /// Those on the shelf: a deleted one stays until its copy takes over.
  late List<Songbook> _books = widget.books;

  /// The place each had before the last deletion.
  Map<int, int> _before = const {};

  late final AnimationController _moving = AnimationController(
    vsync: this,
    duration: NotebookFarewell.duration,
    value: 1,
  );
  late final Animation<double> _moved = _moving.drive(
    CurveTween(curve: NotebookFarewell.makesRoom),
  );

  @override
  void initState() {
    super.initState();
    BookOpening.away.addListener(_onAway);
  }

  @override
  void didUpdateWidget(BookShelf old) {
    super.didUpdateWidget(old);
    if (identical(widget.books, old.books)) return;
    if (_deleted.isEmpty) {
      _books = widget.books;
    } else {
      _letGoAfterFrame();
    }
  }

  Iterable<Songbook> get _deleted {
    final left = {for (final book in widget.books) book.id};
    return _books.where((book) => !left.contains(book.id));
  }

  void _onAway() {
    if (_deleted.isNotEmpty) _letGoAfterFrame();
  }

  void _letGoAfterFrame() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _letGo());

  /// The copy of a deleted notebook comes in the very frame that takes the
  /// notebook away.
  void _letGo() {
    if (!mounted) return;
    final deleted = _deleted.toList();
    // Deleted from inside: first it closes and comes back to its place.
    if (deleted.isEmpty ||
        deleted.any((book) => book.id == BookOpening.away.value)) {
      return;
    }
    final seen =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (seen) {
      final screen = Offset.zero & MediaQuery.sizeOf(context);
      for (final book in deleted) {
        final place = BookOpening.places[book.id]?.call();
        if (place == null || !place.overlaps(screen)) continue;
        NotebookFarewell.play(
          context,
          songbookId: book.id,
          title: book.title,
          songsLabel: context.l10n.songCount(book.songCount),
          place: place,
        );
      }
    }
    setState(() {
      _before = {for (final (i, book) in _books.indexed) book.id: i};
      _books = widget.books;
    });
    if (seen) _moving.forward(from: 0);
  }

  @override
  void dispose() {
    BookOpening.away.removeListener(_onAway);
    _moving.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _books.isEmpty ? widget.empty : _shelf();

  Widget _shelf() => SliverPadding(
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
          itemCount: _books.length,
          itemBuilder: (context, i) => _ShelfBook(
            key: ValueKey(_books[i].id),
            book: _books[i],
            move: _MoveUp(
              _moved,
              from: _before[_books[i].id] ?? i,
              to: i,
              columns: columns,
              gap: _gap,
            ),
          ),
        );
      },
    ),
  );
}

/// Paints a notebook on its way from the place it had to the one it has.
class _MoveUp extends FlowDelegate {
  new(
    this.moved, {
    required this.from,
    required this.to,
    required this.columns,
    required this.gap,
  }) : super(repaint: from == to ? null : moved);

  final Animation<double> moved;
  final int from;
  final int to;
  final int columns;
  final double gap;

  @override
  void paintChildren(FlowPaintingContext context) {
    final left = 1 - moved.value;
    final across = from % columns - to % columns;
    final down = from ~/ columns - to ~/ columns;
    context.paintChild(
      0,
      transform: Matrix4.translationValues(
        across * (context.size.width + gap) * left,
        down * (context.size.height + gap) * left,
        0,
      ),
    );
  }

  @override
  bool shouldRepaint(_MoveUp old) =>
      old.moved != moved ||
      old.from != from ||
      old.to != to ||
      old.columns != columns ||
      old.gap != gap;
}

/// A notebook in its place; the place stays empty while it is open or raised
/// over its menu.
class _ShelfBook extends StatefulWidget {
  const new({super.key, required this.book, required this.move});
  final Songbook book;
  final _MoveUp move;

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
      // Unwrapped: the cover is a layer of its own.
      // Unclipped: its shadow goes past its place.
      child: Flow.unwrapped(
        delegate: widget.move,
        clipBehavior: Clip.none,
        children: [cover],
      ),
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
