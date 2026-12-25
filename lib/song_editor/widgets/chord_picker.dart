import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

/// Lets the user choose the chord on [word]: a null chord takes it away, null
/// means they changed their mind.
Future<({String? chord})?> showChordPicker(
  BuildContext context, {
  required SourceWord word,
  required List<Chord> used,
  required Notation notation,
}) => showAppSheet<({String? chord})>(
  context,
  title: word.text.isEmpty
      ? context.l10n.editorChordAlone
      : context.l10n.editorChordOn(word.text),
  builder: (_) => _ChordPicker(word: word, used: used, notation: notation),
);

class _ChordPicker extends StatefulWidget {
  const new({required this.word, required this.used, required this.notation});

  final SourceWord word;
  final List<Chord> used;
  final Notation notation;

  @override
  State<_ChordPicker> createState() => _ChordPickerState();
}

class _ChordPickerState extends State<_ChordPicker> {
  static const _qualities = [
    '',
    'm',
    '7',
    'm7',
    'maj7',
    'sus4',
    'sus2',
    '6',
    '9',
    'dim',
    'aug',
  ];

  /// Notes more often written with a flat.
  static const _flats = {3, 8, 10};

  late int _root = Chord.tryParse(widget.word.chord ?? '')?.root ?? 0;

  String _name(Chord chord) =>
      chord.format(widget.notation, preferFlats: chord.flat);

  Chord _chord(int root, [String suffix = '']) =>
      Chord(root: root, suffix: suffix, flat: _flats.contains(root));

  Widget _choice(Chord chord) => _Option(
    label: _name(chord),
    onTap: () => Navigator.pop(context, (chord: _name(chord))),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (widget.used.isNotEmpty) ...[
            Text(l10n.editorChordsUsed, style: AppText.headline),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final chord in widget.used) _choice(chord)],
            ),
            const SizedBox(height: 2),
            Text(l10n.editorChordsAll, style: AppText.headline),
          ],
          // First the note, then which of its chords.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var root = 0; root < 12; root++)
                _Option(
                  label: _name(_chord(root)),
                  selected: root == _root,
                  onTap: () => setState(() => _root = root),
                ),
            ],
          ),
          const Hairline(),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final quality in _qualities) _choice(_chord(_root, quality)),
            ],
          ),
          if (widget.word.chord != null)
            Center(
              child: Pressable(
                onTap: () => Navigator.pop(context, (chord: null)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      Icon(
                        CupertinoIcons.trash,
                        size: 19,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      Text(
                        l10n.editorChordRemove,
                        style: AppText.body.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const new({required this.label, required this.onTap, this.selected});

  final String label;
  final VoidCallback onTap;

  /// Null when touching it is the whole choice.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      selected: selected,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.short),
        constraints: const BoxConstraints(minWidth: 50, minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: ShapeDecoration(
          color: selected ?? false ? c.tag : c.card,
          shape: const StadiumBorder(),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: AppText.body.copyWith(
              fontWeight: FontWeight.w600,
              color: selected ?? false ? c.tagInk : c.text,
            ),
          ),
        ),
      ),
    );
  }
}
