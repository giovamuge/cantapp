import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/import/bloc/imports_bloc.dart';
import 'package:cantapp/import/widgets/import_art.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

/// The page under the light. Pages already read fly off the pile; when the
/// titles are found they rise from it.
class PageBeingRead extends StatefulWidget {
  const new({
    super.key,
    required this.job,
    required this.reading,
    required this.titles,
  });
  final ImportJob job;
  final bool reading;
  final List<String> titles;

  @override
  State<PageBeingRead> createState() => _PageBeingReadState();
}

class _PageBeingReadState extends State<PageBeingRead> {
  static const _width = 172.0;
  static const double _height = _width / PrintedSheet.aspectRatio;

  /// Pages can be read faster than they can be watched.
  static const _pace = Duration(milliseconds: 520);
  Timer? _timer;
  int _shown = 1;

  int get _latest => math.max(
    1,
    math.min(widget.job.page + 1, math.max(1, widget.job.pageCount)),
  );

  @override
  void didUpdateWidget(PageBeingRead old) {
    super.didUpdateWidget(old);
    _follow();
  }

  void _follow() {
    if (_shown == _latest || (_timer?.isActive ?? false)) return;
    setState(() => _shown = _latest);
    _timer = Timer(_pace, () {
      if (mounted) _follow();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: _height + 8,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          for (final (angle, dx) in const [(0.07, 9.0), (-0.05, -7.0)])
            Transform.translate(
              offset: Offset(dx, 3),
              child: Transform.rotate(
                angle: angle,
                child: const SizedBox(
                  width: _width,
                  height: _height,
                  child: PaperShadow(child: SizedBox.expand()),
                ),
              ),
            ),
          AnimatedSwitcher(
            duration: Motion.of(context, const Duration(milliseconds: 440)),
            transitionBuilder: (child, animation) {
              if (child.key == ValueKey(_shown)) {
                return child; // Already there, under the one that leaves.
              }
              return AnimatedBuilder(
                animation: animation,
                child: child,
                builder: (_, child) {
                  final gone = Curves.easeInCubic.transform(
                    1 - animation.value,
                  );
                  return Transform.translate(
                    offset: Offset(-320 * gone, -30 * gone),
                    child: Transform.rotate(angle: -0.35 * gone, child: child),
                  );
                },
              );
            },
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [?current, ...previous],
            ),
            child: _SourcePage(
              key: ValueKey(_shown),
              path: widget.job.sourcePath,
              page: _shown,
            ),
          ),
          SizedBox(
            width: _width,
            height: _height,
            child: AnimatedOpacity(
              opacity: widget.reading ? 1 : 0,
              duration: Motion.of(context, Motion.medium),
              child: TickerMode(
                enabled: widget.reading,
                child: const ReadingLight(),
              ),
            ),
          ),
          for (final (i, title) in widget.titles.indexed)
            _FoundTitle(title: title, index: i, count: widget.titles.length),
        ],
      ),
    ),
  );
}

/// A title that comes up from the page, one after the other.
class _FoundTitle extends StatelessWidget {
  const new({required this.title, required this.index, required this.count});
  final String title;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final side = index.isEven ? -1.0 : 1.0;
    final target = Offset(side * 44, (index - (count - 1) / 2) * 37);
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Motion.of(context, Duration(milliseconds: 420 + index * 90)),
      curve: Interval(
        index * 90 / (420 + index * 90),
        1,
        curve: Curves.easeOutBack,
      ),
      builder: (_, t, child) => Transform.translate(
        offset: Offset(target.dx * t, target.dy + 24 * (1 - t)),
        child: Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.scale(scale: 0.7 + 0.3 * t, child: child),
        ),
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.card,
          shape: const StadiumBorder(),
          shadows: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 210),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.callout.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}

/// A page of the original, or a drawn one while there is none to show.
class _SourcePage extends StatelessWidget {
  const new({required this.path, required this.page, super.key});

  final String? path;
  final int page;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    final Widget? content = switch (path) {
      null => null,
      _ when path.toLowerCase().endsWith('.pdf') => PdfDocumentViewBuilder.file(
        path,
        builder: (context, document) => document == null
            ? const SizedBox.expand()
            : PdfPageView(
                document: document,
                pageNumber: math.min(page, document.pages.length),
                maximumDpi: 110,
                backgroundColor: Colors.white,
                decoration: const BoxDecoration(color: Colors.white),
              ),
      ),
      _ => Image.file(File(path), fit: BoxFit.cover, cacheWidth: 520),
    };
    // Painted once, then moved as it is.
    return RepaintBoundary(
      child: SizedBox(
        width: _PageBeingReadState._width,
        height: _PageBeingReadState._height,
        child: content == null
            ? PrintedSheet(width: _PageBeingReadState._width, seed: page)
            : PaperShadow(child: content),
      ),
    );
  }
}
