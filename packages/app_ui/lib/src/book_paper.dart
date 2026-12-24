import 'package:app_ui/src/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Gives a page the paper of a notebook, a little creamier than the app's, in
/// the dark a little lighter, so that a leaf is seen turning.
class BookPaperTheme extends StatelessWidget {
  const new({super.key, required this.child});
  final Widget child;

  static const _light = Color(0xFFF9F3E7);
  static const _dark = Color(0xFF231B14);

  static AppColors colorsOf(BuildContext context) => context.colors.copyWith(
    page: Theme.of(context).brightness == Brightness.dark ? _dark : _light,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = colorsOf(context);
    return Theme(
      data: theme.copyWith(
        scaffoldBackgroundColor: colors.page,
        extensions: [colors],
      ),
      child: child,
    );
  }
}

/// What makes a sheet the right-hand page of an open book: the paper sinking
/// into the fold on the left and the edges of the pages below on the right.
class BookFold extends StatelessWidget {
  const new({super.key});

  static const _fold = 34.0;
  static const _shade = Color(0xFF3C2A18);

  static void paintOn(Canvas canvas, Size size, {required bool dark}) {
    final k = dark ? 1.6 : 1.0;
    final shade = dark ? Colors.black : _shade;
    final fold = Rect.fromLTWH(0, 0, _fold, size.height);
    canvas.drawRect(
      fold,
      Paint()
        ..shader = LinearGradient(
          colors: [
            shade.withValues(alpha: 0.34 * k),
            shade.withValues(alpha: 0.13 * k),
            shade.withValues(alpha: 0.04 * k),
            shade.withValues(alpha: 0),
          ],
          stops: const [0, 0.22, 0.6, 1],
        ).createShader(fold),
    );
    final edge = dark ? const Color(0xFFF3D9B8) : _shade;
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(size.width - 1.5 - i * 2.5, 0, 0.7, size.height),
        Paint()..color = edge.withValues(alpha: 0.22 - i * 0.06),
      );
    }
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      painter: _FoldPainter(Theme.of(context).brightness == Brightness.dark),
      size: Size.infinite,
    ),
  );
}

class _FoldPainter extends CustomPainter {
  const new(this.dark);
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) =>
      BookFold.paintOn(canvas, size, dark: dark);

  @override
  bool shouldRepaint(_FoldPainter old) => old.dark != dark;
}

/// Marks a page reached from inside a songbook, bound like the index.
class BookSheet extends InheritedWidget {
  const new({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BookSheet>() != null;

  @override
  bool updateShouldNotify(BookSheet old) => false;
}

/// The title page: the name of the songbook between two rules, then the
/// heading of the index. [compact] leaves the name alone, to make room.
class BookTitlePage extends StatelessWidget {
  const new({
    super.key,
    required this.title,
    required this.songsLabel,
    required this.indexTitle,
    this.compact = false,
  });
  final String title;

  /// How many songs it has, in words; empty until they are known.
  final String songsLabel;

  /// Heading of the index.
  final String indexTitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = Semantics(
      header: true,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: AppText.largeTitle,
      ),
    );
    if (compact) return SizedBox(width: double.infinity, child: name);
    final rule = DecoratedBox(
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(
            color: c.text.withValues(alpha: 0.55),
            width: 0.8,
          ),
        ),
      ),
      child: const SizedBox(width: 72, height: 4),
    );
    return Column(
      children: [
        const SizedBox(height: 32),
        rule,
        const SizedBox(height: 24),
        name,
        const SizedBox(height: 8),
        Text(songsLabel, style: AppText.callout.copyWith(color: c.secondary)),
        const SizedBox(height: 24),
        rule,
        const SizedBox(height: 48),
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            header: true,
            child: Text(indexTitle, style: AppText.headline),
          ),
        ),
      ],
    );
  }
}

/// The dots that lead the eye from a title to its number.
class IndexLeader extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _LeaderPainter(context.colors.secondary.withValues(alpha: 0.55)),
    size: const Size(double.infinity, 22),
  );
}

class _LeaderPainter extends CustomPainter {
  const new(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    // From the right, so that the dots of every row line up.
    for (var x = size.width - 2; x > 2; x -= 6) {
      canvas.drawCircle(Offset(x, size.height * 0.72), 0.8, paint);
    }
  }

  @override
  bool shouldRepaint(_LeaderPainter old) => old.color != color;
}
