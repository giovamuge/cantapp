import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

/// How a chord is called out loud: "Mi minore" rather than "Mi-".
String _spokenName(
  AppLocalizations l10n,
  Chord chord,
  Notation notation, {
  required bool preferFlats,
}) {
  final note = Chord(
    root: chord.root,
    suffix: '',
  ).format(notation, preferFlats: preferFlats);
  if (chord.bass != null) {
    return chord.format(notation, preferFlats: preferFlats);
  }
  return switch (chord.suffix) {
    '' => l10n.chordMajor(note),
    'm' || 'min' => l10n.chordMinor(note),
    _ => chord.format(notation, preferFlats: preferFlats),
  };
}

/// How a position is read out: the frets from the lowest string.
String _spokenFrets(AppLocalizations l10n, GuitarShape shape) =>
    l10n.chordFrets(
      [
        for (final fret in shape.frets)
          if (fret < 0) l10n.chordMutedString else '$fret',
      ].join(' '),
    );

/// Half-height sheet with one chord, large enough to copy from a stand.
Future<void> showChordSheet(
  BuildContext context, {
  required Chord chord,
  required Notation notation,
  required bool preferFlats,
}) {
  final shape = guitarShapeFor(chord);
  return showAppSheet<void>(
    context,
    title: _spokenName(context.l10n, chord, notation, preferFlats: preferFlats),
    builder: (context) => Column(
      children: [
        Semantics(
          label: _spokenFrets(context.l10n, shape),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: CustomPaint(
              size: const Size(230, 250),
              painter: _DiagramPainter(
                shape,
                context.colors.text,
                AppColors.brand,
              ),
            ),
          ),
        ),
        if (shape.simplified)
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, 12),
            child: Text(
              context.l10n.chordSimplified,
              style: AppText.callout.copyWith(color: context.colors.secondary),
            ),
          ),
      ],
    ),
  );
}

/// The chords of the song, as played, on a card above the words.
class ChordStrip extends StatelessWidget {
  const new({
    super.key,
    required this.chords,
    required this.notation,
    required this.preferFlats,
    required this.onTap,
  });

  /// Distinct chords in order of appearance, already transposed.
  final List<Chord> chords;
  final Notation notation;
  final bool preferFlats;
  final ValueChanged<Chord> onTap;

  static const _cell = 82.0;

  @override
  Widget build(BuildContext context) {
    final scaler = _ChordCard.scalerOf(context);
    return SizedBox(
      height: 116 + (scaler.scale(15) - 15) * 1.3,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.colors.card,
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, box) => chords.length * _cell <= box.maxWidth - 12
              ? Row(
                  children: [
                    for (final c in chords)
                      Expanded(
                        child: _ChordCard(
                          chord: c,
                          notation: notation,
                          preferFlats: preferFlats,
                          onTap: () => onTap(c),
                        ),
                      ),
                  ],
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  itemExtent: _cell,
                  itemCount: chords.length,
                  itemBuilder: (_, i) => _ChordCard(
                    chord: chords[i],
                    notation: notation,
                    preferFlats: preferFlats,
                    onTap: () => onTap(chords[i]),
                  ),
                ),
        ),
      ),
    );
  }
}

/// One chord of the strip: its name and where the fingers go.
class _ChordCard extends StatelessWidget {
  const new({
    required this.chord,
    required this.notation,
    required this.preferFlats,
    required this.onTap,
  });

  final Chord chord;
  final Notation notation;
  final bool preferFlats;
  final VoidCallback onTap;

  static TextScaler scalerOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = context.colors.text;
    final shape = guitarShapeFor(chord);
    return Pressable(
      label: l10n.chordLabel(
        _spokenName(l10n, chord, notation, preferFlats: preferFlats),
        _spokenFrets(l10n, shape),
      ),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            chord.format(notation, preferFlats: preferFlats),
            maxLines: 1,
            textScaler: scalerOf(context),
            style: AppText.callout.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          CustomPaint(
            size: const Size(62, 70),
            painter: _DiagramPainter(shape, ink, ink),
          ),
        ],
      ),
    );
  }
}

extension on GuitarShape;

class _DiagramPainter extends CustomPainter {
  new(this.shape, this.ink, this.accent);
  final GuitarShape shape;
  final Color ink;
  final Color accent;

  static const _frets = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final firstFret = shape.maxFret <= _frets ? 1 : shape.minFret;
    // Small diagrams and the large one share proportions.
    final u = size.width / 62;
    final top = 11.0 * u;
    final left = (firstFret > 1 ? 14.0 : 7.0) * u;
    final width = size.width - left - 7 * u;
    final height = size.height - top - 2 * u;
    final stringGap = width / 5;
    final fretGap = height / _frets;
    final line = Paint()
      ..color = ink.withValues(alpha: 0.28)
      ..strokeWidth = 1;

    for (var s = 0; s < 6; s++) {
      final x = left + s * stringGap;
      canvas.drawLine(Offset(x, top), Offset(x, top + height), line);
    }
    for (var f = 0; f <= _frets; f++) {
      final y = top + f * fretGap;
      canvas.drawLine(
        Offset(left, y),
        Offset(left + width, y),
        f == 0 && firstFret == 1
            ? (Paint()
                ..color = ink
                ..strokeWidth = 1.2 + 1.3 * u)
            : line,
      );
    }
    if (firstFret > 1) {
      _text(
        canvas,
        '$firstFret',
        Offset(0, top + fretGap / 2 - 5.5 * u),
        9 * u,
      );
    }

    final dot = Paint()..color = accent;
    for (var s = 0; s < 6; s++) {
      final fret = shape.frets[s];
      final x = left + s * stringGap;
      if (fret < 0) {
        _text(canvas, '×', Offset(x - 2.6 * u, -1.5 * u), 9 * u);
      } else if (fret == 0) {
        canvas.drawCircle(
          Offset(x, top - 6 * u),
          2.2 * u,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.6 + 0.4 * u,
        );
      } else {
        final y = top + (fret - firstFret + 0.5) * fretGap;
        canvas.drawCircle(Offset(x, y), stringGap * 0.42, dot);
      }
    }
  }

  void _text(Canvas canvas, String text, Offset at, double size) {
    TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(color: ink.withValues(alpha: 0.7), fontSize: size),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, at)
      ..dispose();
  }

  @override
  bool shouldRepaint(_DiagramPainter old) =>
      old.shape != shape || old.ink != ink || old.accent != accent;
}
