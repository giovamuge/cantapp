import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/source/source.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:song_format/song_format.dart';

/// How large the score is, and which side of it is seen when it is larger than
/// the screen: 0 is the left, 1 the right.
typedef ScoreView = ({double scale, double side});

const ScoreView wholeScore = (scale: 1, side: 0);
const double maxScoreScale = 3;

/// The sheet music of a song, cut from its original: piece after piece, as
/// wide as the screen, drawn only when seen. Below a [SourceScope].
class ScoreSliver extends StatelessWidget {
  const new({
    required this.parts,
    required this.view,
    required this.padding,
    super.key,
  });

  final List<ScorePart> parts;
  final ValueNotifier<ScoreView> view;

  /// Space at the sides.
  final double padding;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SourceCubit>().state;
    return switch (state) {
      SourceInProgress() => const SliverToBoxAdapter(),
      SourceSuccess(:final path, :final songbook) => _Pages(
        path: path,
        isPdf: songbook.kind == SourceKind.pdf,
        parts: parts,
        view: view,
        padding: padding,
      ),
      SourceFailure() => SliverToBoxAdapter(
        child: SizedBox(
          height: 320,
          child: EmptyState(
            icon: CupertinoIcons.doc_text,
            title: context.l10n.sourceMissingTitle,
            message: context.l10n.sourceMissingMessage,
          ),
        ),
      ),
    };
  }
}

/// Keeps the original open while its pieces are shown.
class _Pages extends StatefulWidget {
  const new({
    required this.path,
    required this.isPdf,
    required this.parts,
    required this.view,
    required this.padding,
  });

  final String path;
  final bool isPdf;
  final List<ScorePart> parts;
  final ValueNotifier<ScoreView> view;
  final double padding;

  @override
  State<_Pages> createState() => _PagesState();
}

class _PagesState extends State<_Pages> {
  late final Future<PdfDocument>? _document = widget.isPdf
      ? PdfDocument.openFile(widget.path)
      : null;

  @override
  void initState() {
    super.initState();
    // Each piece says for itself that it could not be drawn.
    _document?.ignore();
  }

  @override
  void dispose() {
    unawaited(_close());
    super.dispose();
  }

  Future<void> _close() async {
    try {
      await (await _document)?.dispose();
    } on Object {
      // It never opened.
    }
  }

  /// The piece as a picture [width] pixels wide.
  Future<ui.Image?> _draw(ScorePart part, int width) async {
    final full = width / (part.right - part.left);
    final document = await _document;
    if (document == null) {
      final codec = await ui.instantiateImageCodecWithSize(
        await ui.ImmutableBuffer.fromFilePath(widget.path),
        getTargetSize: (own, _) =>
            ui.TargetImageSize(width: math.min(own, full.round())),
      );
      final page = (await codec.getNextFrame()).image;
      codec.dispose();
      return page;
    }
    final page = document.pages[part.page - 1];
    final fullHeight = full * page.height / page.width;
    final drawn = await page.render(
      x: (part.left * full).round(),
      y: (part.top * fullHeight).round(),
      width: width,
      height: (width / part.ratio).round(),
      fullWidth: full,
      fullHeight: fullHeight,
      backgroundColor: 0xffffffff,
    );
    if (drawn == null) return null;
    try {
      return await drawn.createImage();
    } finally {
      drawn.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.symmetric(horizontal: widget.padding),
    sliver: SliverList.separated(
      itemCount: widget.parts.length,
      separatorBuilder: (_, _) => const SizedBox(height: Space.l),
      itemBuilder: (context, i) => _Piece(
        key: ValueKey(widget.parts[i]),
        part: widget.parts[i],
        // A photo comes whole, and only the piece is painted.
        isCut: widget.isPdf,
        draw: _draw,
        view: widget.view,
      ),
    ),
  );
}

class _Piece extends StatefulWidget {
  const new({
    required this.part,
    required this.isCut,
    required this.draw,
    required this.view,
    super.key,
  });

  final ScorePart part;
  final bool isCut;
  final Future<ui.Image?> Function(ScorePart part, int width) draw;
  final ValueNotifier<ScoreView> view;

  @override
  State<_Piece> createState() => _PieceState();
}

class _PieceState extends State<_Piece> {
  /// Sharp when enlarged, within about 20 MB for a page.
  static const _maxWidth = 1800;

  final _image = ValueNotifier<ui.Image?>(null);
  var _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    final pixels =
        MediaQuery.sizeOf(context).shortestSide *
        MediaQuery.devicePixelRatioOf(context);
    unawaited(_load(math.min(_maxWidth, (pixels * 1.5).round())));
  }

  Future<void> _load(int width) async {
    try {
      final image = await widget.draw(widget.part, width);
      if (mounted) {
        _image.value = image;
      } else {
        image?.dispose();
      }
    } on Object catch (error, stackTrace) {
      // Scrolled away and closed meanwhile, or a damaged page: it stays blank.
      if (!mounted) return;
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
    }
  }

  @override
  void dispose() {
    _image.value?.dispose();
    _image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = widget.part;
    final painting = RepaintBoundary(
      child: CustomPaint(
        painter: _ScorePainter(
          image: _image,
          view: widget.view,
          source: widget.isCut
              ? const Rect.fromLTRB(0, 0, 1, 1)
              : Rect.fromLTRB(part.left, part.top, part.right, part.bottom),
          filter: paperFilter(
            context.colors.page,
            isDark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
      ),
    );
    return Semantics(
      image: true,
      label: context.l10n.songScore,
      child: ValueListenableBuilder(
        valueListenable: widget.view,
        // Only its height depends on how large it is.
        builder: (context, view, child) =>
            AspectRatio(aspectRatio: part.ratio / view.scale, child: child),
        child: painting,
      ),
    );
  }
}

/// Makes the white of a score the [page] of the app: by night the notes are
/// light on dark, and marks in color keep their color.
@visibleForTesting
ColorFilter paperFilter(Color page, {required bool isDark}) {
  if (!isDark) return ColorFilter.mode(page, BlendMode.modulate);
  // Turns light into dark without turning red into green.
  const turned = [
    [0.574, -1.430, -0.144],
    [-0.426, -0.430, -0.144],
    [-0.426, -1.430, 0.856],
  ];
  return ColorFilter.matrix([
    for (final (row, base) in [
      (turned[0], page.r),
      (turned[1], page.g),
      (turned[2], page.b),
    ]) ...[for (final value in row) value * (1 - base), 0, 255],
    ...[0, 0, 0, 1, 0],
  ]);
}

class _ScorePainter extends CustomPainter {
  new({
    required this.image,
    required this.view,
    required this.source,
    required this.filter,
  }) : super(repaint: Listenable.merge([image, view]));

  final ValueListenable<ui.Image?> image;
  final ValueListenable<ScoreView> view;

  /// The part of the picture to show, from 0 to 1.
  final Rect source;
  final ColorFilter filter;

  @override
  void paint(Canvas canvas, Size size) {
    final image = this.image.value;
    if (image == null) return;
    final (:scale, :side) = view.value;
    final width = source.width / scale;
    final left = source.left + (source.width - width) * side;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(
        left * image.width,
        source.top * image.height,
        width * image.width,
        source.height * image.height,
      ),
      Offset.zero & size,
      Paint()
        ..colorFilter = filter
        ..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_ScorePainter old) =>
      old.image != image ||
      old.view != view ||
      old.source != source ||
      old.filter != filter;
}
