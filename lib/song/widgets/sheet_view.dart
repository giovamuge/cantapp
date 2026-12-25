import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/song/widgets/chord_line.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

/// How chords are shown: everything the sheet needs besides the document.
@immutable
class ChordDisplay {
  const new({
    required this.shift,
    required this.notation,
    required this.preferFlats,
    required this.visible,
  });

  /// Semitones applied to every chord: transpose minus capo.
  final int shift;
  final Notation notation;
  final bool preferFlats;
  final bool visible;

  String format(Segment s) {
    final c = s.parsedChord;
    return c == null
        ? s.chord!
        : c.transpose(shift).format(notation, preferFlats: preferFlats);
  }

  @override
  bool operator ==(Object other) =>
      other is ChordDisplay &&
      other.shift == shift &&
      other.notation == notation &&
      other.preferFlats == preferFlats &&
      other.visible == visible;

  @override
  int get hashCode => Object.hash(shift, notation, preferFlats, visible);
}

/// The song body as a lazily built sliver: only visible lines are laid out.
class SheetSliver extends StatelessWidget {
  const new({
    super.key,
    required this.document,
    required this.display,
    required this.fontScale,
    this.follow,
    this.onChordTap,
  });

  final SongDocument document;
  final ChordDisplay display;
  final double fontScale;

  /// When set, sung lines show which one is being sung and can be picked.
  final SheetFollow? follow;
  final ValueChanged<Chord>? onChordTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final withChords = display.visible && document.hasChords;
    // Without chords the words have the page to themselves.
    final size = (withChords ? 19 : 21) * fontScale;
    final base = DefaultTextStyle.of(context).style;
    final look = _SheetLook(
      lyric: base.merge(
        TextStyle(
          fontSize: size,
          height: 1.3,
          letterSpacing: -0.3,
          color: c.text,
        ),
      ),
      chord: base.merge(
        TextStyle(
          fontSize: size * 0.68,
          height: 1.2,
          fontWeight: FontWeight.w600,
          color: c.tagInk,
        ),
      ),
      section: base.merge(
        TextStyle(
          fontSize: 17 * fontScale,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: c.secondary,
        ),
      ),
      tag: ChordTagStyle(
        color: c.tag,
        padding: EdgeInsets.symmetric(
          horizontal: size * 0.34,
          vertical: size * 0.09,
        ),
        radius: size * 0.34,
        gap: size * 0.16,
      ),
      lineGap: size * (withChords ? 0.42 : 0.40),
      // Clearly more than from one line to the next.
      stanzaGap: size * 1.7,
    );
    final lines = document.lines;

    return SliverList.builder(
      itemCount: lines.length,
      itemBuilder: (context, i) {
        final line = lines[i];
        if (line is BlankLine && !line.inChorus) {
          return SizedBox(height: look.stanzaGap);
        }
        final child = switch (line) {
          BlankLine() => SizedBox(height: look.stanzaGap / 2),
          CommentLine(:final text) => _SectionName(text, look: look),
          LyricLine() => _LyricLineView(
            line: line,
            display: display,
            look: look,
            onChordTap: onChordTap,
          ),
        };
        final framed = !line.inChorus
            ? child
            : _ChorusEdge(
                child: !_opensUnnamedChorus(lines, i)
                    ? child
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionName(context.l10n.sheetChorus, look: look),
                          child,
                        ],
                      ),
              );
        final follow = this.follow;
        if (follow == null || line is! LyricLine || !line.hasLyrics) {
          return framed;
        }
        return _FollowedLine(index: i, follow: follow, child: framed);
      },
    );
  }

  /// A chorus marked in the source without a label of its own.
  static bool _opensUnnamedChorus(List<SongLine> lines, int i) {
    if (lines[i] is! LyricLine || !lines[i].inChorus) return false;
    if (i == 0) return true;
    final before = lines[i - 1];
    if (before.inChorus) return false;
    return before is! CommentLine;
  }
}

/// The name of a part of the song.
class _SectionName extends StatelessWidget {
  const new(this.name, {required this.look});
  final String name;
  final _SheetLook look;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: look.lineGap),
    child: Text(name, style: look.section),
  );
}

/// The chorus is set back behind a line, as in printed songbooks: found at a
/// glance while playing. Line after line it is one stroke.
class _ChorusEdge extends StatelessWidget {
  const new({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        left: BorderSide(
          color: context.colors.text.withValues(alpha: 0.28),
          width: 2,
        ),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.only(left: Space.l),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

class _SheetLook {
  const new({
    required this.lyric,
    required this.chord,
    required this.section,
    required this.tag,
    required this.lineGap,
    required this.stanzaGap,
  });
  final TextStyle lyric;
  final TextStyle chord;
  final TextStyle section;
  final ChordTagStyle tag;
  final double lineGap;
  final double stanzaGap;
}

class _LyricLineView extends StatelessWidget {
  const new({
    required this.line,
    required this.display,
    required this.look,
    this.onChordTap,
  });

  final LyricLine line;
  final ChordDisplay display;
  final _SheetLook look;
  final ValueChanged<Chord>? onChordTap;

  @override
  Widget build(BuildContext context) {
    final withChords = display.visible && line.hasChords;
    if (!withChords && !line.hasLyrics) {
      return const SizedBox.shrink(); // Chord-only line, chords hidden.
    }
    return Padding(
      padding: EdgeInsets.only(bottom: look.lineGap),
      child: withChords
          ? ChordLyricLine(
              cells: line.cells,
              display: display,
              chordStyle: look.chord,
              // An intro is a row of chords: no empty line of words under it.
              lyricStyle: line.hasLyrics
                  ? look.lyric
                  : look.lyric.copyWith(fontSize: 1),
              tagStyle: look.tag,
              onChordTap: onChordTap,
            )
          : Text(line.plainText, style: look.lyric),
    );
  }
}

/// What the sheet needs to show a followed song: the line being sung, what
/// to do when the singer picks another, and where each built line is.
class SheetFollow {
  new({required this.current, required this.onPick});

  final ValueListenable<int?> current;
  final ValueChanged<int> onPick;

  final _built = <int, BuildContext>{};

  /// Scrolls [line] to eye level. Returns false when it is not built yet.
  bool reveal(int line, {required Duration duration}) {
    final context = _built[line];
    if (context == null || !context.mounted) return false;
    Scrollable.ensureVisible(
      context,
      alignment: 0.28,
      duration: duration,
      curve: Motion.enter,
    );
    return true;
  }

  /// The first sung line whose bottom is below the top of [viewport].
  int? firstVisible(RenderBox viewport) {
    int? best;
    for (final MapEntry(key: line, value: context) in _built.entries) {
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      final bottom = box
          .localToGlobal(Offset(0, box.size.height), ancestor: viewport)
          .dy;
      if (bottom > 0 && (best == null || line < best)) best = line;
    }
    return best;
  }
}

/// A sung line while following: full strength when it is the one being
/// sung, faded otherwise; a long press makes it the current one. Rebuilds
/// only when its own role changes, not on every line change.
class _FollowedLine extends StatefulWidget {
  const new({required this.index, required this.follow, required this.child});

  final int index;
  final SheetFollow follow;
  final Widget child;

  @override
  State<_FollowedLine> createState() => _FollowedLineState();
}

enum _Role { off, current, other }

class _FollowedLineState extends State<_FollowedLine> {
  late _Role _role = _roleOf(widget.follow.current.value);

  _Role _roleOf(int? current) => current == null
      ? _Role.off
      : current == widget.index
      ? _Role.current
      : _Role.other;

  @override
  void initState() {
    super.initState();
    widget.follow._built[widget.index] = context;
    widget.follow.current.addListener(_changed);
  }

  @override
  void didUpdateWidget(_FollowedLine old) {
    super.didUpdateWidget(old);
    if (old.follow != widget.follow || old.index != widget.index) {
      old.follow.current.removeListener(_changed);
      if (old.follow._built[old.index] == context) {
        old.follow._built.remove(old.index);
      }
      widget.follow._built[widget.index] = context;
      widget.follow.current.addListener(_changed);
      _role = _roleOf(widget.follow.current.value);
    }
  }

  @override
  void dispose() {
    widget.follow.current.removeListener(_changed);
    if (widget.follow._built[widget.index] == context) {
      widget.follow._built.remove(widget.index);
    }
    super.dispose();
  }

  void _changed() {
    final role = _roleOf(widget.follow.current.value);
    if (role != _role) setState(() => _role = role);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: _role == _Role.off
          ? null
          : () => widget.follow.onPick(widget.index),
      child: AnimatedOpacity(
        opacity: _role == _Role.other ? 0.38 : 1,
        duration: Motion.of(context, Motion.medium),
        curve: Motion.enter,
        child: widget.child,
      ),
    );
  }
}
