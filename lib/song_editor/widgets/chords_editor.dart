import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/settings/settings.dart';
import 'package:cantapp/song_editor/widgets/chord_picker.dart';
import 'package:cantapp/song_editor/widgets/chord_text.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

/// The song as it will look: touching a word puts a chord on it.
class ChordsEditor extends StatelessWidget {
  const new({required this.body, super.key});

  final ChordTextController body;

  Future<void> _choose(
    BuildContext context,
    SourceWord word,
    Notation notation,
  ) async {
    final text = body.text;
    final choice = await showChordPicker(
      context,
      word: word,
      used: _usedIn(text),
      notation: notation,
    );
    if (choice == null) return;
    unawaited(HapticFeedback.lightImpact());
    body.place(word, choice.chord);
  }

  /// The chords already in the song, each once: most often the next is one of
  /// them.
  static List<Chord> _usedIn(String text) => {
    for (final line in sourceLines(text))
      for (final word in line.words)
        if (word.chord case final chord?) ?Chord.tryParse(chord),
  }.toList();

  @override
  Widget build(BuildContext context) {
    final notation = context.select<SettingsCubit, Notation>(
      (cubit) => cubit.state.notation,
    );
    return ListenableBuilder(
      listenable: body,
      builder: (context, _) {
        final text = body.text;
        if (text.trim().isEmpty) {
          return EmptyState(
            icon: CupertinoIcons.music_note,
            title: context.l10n.editorChords,
            message: context.l10n.editorNoWords,
          );
        }
        final lines = sourceLines(text);
        final list = ListView.builder(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.paddingOf(context).bottom + 24 + GlassButton.size,
          ),
          itemCount: lines.length + 1,
          itemBuilder: (context, i) => i == 0
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    context.l10n.editorChordsHelp,
                    style: AppText.callout.copyWith(
                      color: context.colors.secondary,
                    ),
                  ),
                )
              : _Line(
                  line: lines[i - 1],
                  notation: notation,
                  proposed: body.proposed,
                  onTap: (word) => _choose(context, word, notation),
                ),
        );
        return Stack(
          children: [
            list,
            Positioned(
              left: 16,
              right: 16,
              bottom: MediaQuery.paddingOf(context).bottom + 8,
              child: _Completion(body: body),
            ),
          ],
        );
      },
    );
  }
}

/// The magic wand, while there are chords to fill in; then what to do with
/// those it proposes.
class _Completion extends StatelessWidget {
  const new({required this.body});

  final ChordTextController body;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = body.proposed.length;
    if (count > 0) {
      return Row(
        spacing: 10,
        children: [
          GlassButton(
            icon: CupertinoIcons.xmark,
            label: l10n.editorDiscardChords,
            onTap: () {
              unawaited(HapticFeedback.lightImpact());
              body.discardProposed();
            },
          ),
          Expanded(
            child: MainButton(
              label: l10n.editorAcceptChords(count),
              onTap: () {
                unawaited(HapticFeedback.mediumImpact());
                body.acceptProposed();
              },
            ),
          ),
        ],
      );
    }
    if (completeChords(body.text).proposed.isEmpty) return const SizedBox();
    return Center(
      child: GlassTextButton(
        icon: CupertinoIcons.wand_stars,
        label: l10n.editorCompleteChords,
        onTap: () {
          unawaited(HapticFeedback.mediumImpact());
          body.propose();
          showMessage(context, l10n.editorCheckChords);
        },
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const new({
    required this.line,
    required this.notation,
    required this.proposed,
    required this.onTap,
  });

  final SourceLine line;
  final Notation notation;
  final Set<int> proposed;
  final ValueChanged<SourceWord> onTap;

  @override
  Widget build(BuildContext context) {
    if (line.label case final label?) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          label,
          style: AppText.headline.copyWith(color: context.colors.secondary),
        ),
      );
    }
    if (line.words.isEmpty) return const SizedBox(height: 18);
    final hasChords = line.words.any((word) => word.chord != null);
    return Wrap(
      children: [
        for (final (i, word) in line.words.indexed)
          _Word(
            word: word,
            notation: notation,
            chordRow: hasChords,
            proposed: proposed.contains(word.start),
            // Parts of one word stay together.
            spaced: i + 1 == line.words.length || !line.words[i + 1].joined,
            onTap: () => onTap(word),
          ),
      ],
    );
  }
}

class _Word extends StatelessWidget {
  const new({
    required this.word,
    required this.notation,
    required this.chordRow,
    required this.proposed,
    required this.spaced,
    required this.onTap,
  });

  final SourceWord word;
  final Notation notation;

  /// Whether the line has chords: without any it has no room for them.
  final bool chordRow;
  final bool proposed;
  final bool spaced;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chord = switch (word.chord) {
      null => null,
      final written => switch (Chord.tryParse(written)) {
        null => written,
        final chord => chord.format(notation, preferFlats: chord.flat),
      },
    };
    return Pressable(
      label: [if (word.text.isNotEmpty) word.text, ?chord].join(', '),
      scale: 0.9,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(right: spaced ? 6 : 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chordRow)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 22),
                child: SwapAnimation(
                  child: chord == null
                      ? const SizedBox()
                      : Padding(
                          key: ValueKey((chord, proposed)),
                          padding: const EdgeInsets.only(right: 4),
                          child: KeyTag(chord, proposed: proposed),
                        ),
                ),
              ),
            Text(word.text, style: AppText.body),
          ],
        ),
      ),
    );
  }
}
