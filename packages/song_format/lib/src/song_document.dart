/// The song model used by the viewer, parsed from ChordPro text.
///
/// ChordPro is the storage format: chords are inline (`[G]Alleluia`),
/// metadata and sections are directives (`{title: ...}`, `{soc}`).
library;

import 'package:song_format/src/chord.dart';
import 'package:song_format/src/song_sections.dart';

/// A run of lyric text with the chord played at its start, if any.
class Segment {
  new(this.chord, this.text)
    : parsedChord = chord == null ? null : Chord.tryParse(chord);

  /// Chord as written in the source when it is not a recognizable chord.
  final String? chord;
  final String text;

  /// Parsed once: the sheet formats it on every transposition.
  final Chord? parsedChord;
}

sealed class SongLine {
  const new({this.section});

  /// The part of the song it belongs to, when it is known.
  final SongSection? section;

  bool get inChorus => section == SongSection.chorus;

  /// The same line in another part of the song.
  SongLine within(SongSection? section);
}

class LyricLine extends SongLine {
  new(this.segments, {super.section});
  final List<Segment> segments;

  @override
  LyricLine within(SongSection? section) =>
      LyricLine(segments, section: section);

  /// The line split into words, each with the segment whose chord sits on it:
  /// the unit the sheet wraps on. Computed once per document.
  late final List<WordCell> cells = [
    for (final s in segments)
      ...switch (_words
          .allMatches(s.text)
          .map((m) => m.group(0)!.replaceAll(' ', _nbsp))
          .toList()) {
        [] => [(chord: s.chord == null ? null : s, word: '')],
        final words => [
          for (var i = 0; i < words.length; i++)
            (chord: i == 0 && s.chord != null ? s : null, word: words[i]),
        ],
      },
  ];

  bool get hasChords => segments.any((s) => s.chord != null);
  bool get hasLyrics => segments.any((s) => s.text.trim().isNotEmpty);
  String get plainText => segments.map((s) => s.text).join();
}

/// A word of a lyric line and the segment carrying the chord placed on it.
typedef WordCell = ({Segment? chord, String word});

final _words = RegExp(r'\S+\s*|\s+');

// Trailing spaces would be dropped from measured widths: non-breaking spaces
// keep the gap between words.
const _nbsp = '\u00A0';

/// A section label or performance note (`{c: Ritornello}`).
class CommentLine extends SongLine {
  const new(this.text, {super.section, this.recalls = false});
  final String text;

  /// Says that the chorus is sung again here, not that it follows.
  final bool recalls;

  @override
  CommentLine within(SongSection? section) =>
      CommentLine(text, section: section, recalls: recalls);
}

class BlankLine extends SongLine {
  const new({super.section});

  @override
  BlankLine within(SongSection? section) => BlankLine(section: section);
}

class SongDocument {
  const new({
    required this.lines,
    this.title,
    this.artist,
    this.key,
    this.capo,
    this.tempo,
  });

  /// Reads ChordPro text; what is not understood is kept as words.
  factory parse(String chordPro) {
    final lines = <SongLine>[];
    String? title;
    String? artist;
    String? key;
    int? capo;
    int? tempo;
    SongSection? section;

    for (final raw in chordPro.split('\n')) {
      final line = raw.trimRight();
      final d = _directive.firstMatch(line.trim());
      if (d != null) {
        final name = d.group(1)!.toLowerCase();
        final value = d.group(2);
        switch (name) {
          case 'title' || 't':
            title = value;
          case 'artist' || 'subtitle' || 'st':
            artist = value;
          case 'key':
            key = value;
          case 'capo':
            capo = int.tryParse(value ?? '');
          case 'tempo':
            tempo = int.tryParse(value ?? '');
          case 'start_of_chorus' ||
              'soc' ||
              'start_of_verse' ||
              'sov' ||
              'start_of_bridge' ||
              'sob':
            section = switch (name) {
              _ when name.endsWith('chorus') || name == 'soc' =>
                SongSection.chorus,
              _ when name.endsWith('bridge') || name == 'sob' =>
                SongSection.bridge,
              _ => SongSection.verse,
            };
            if (value != null && value.isNotEmpty) {
              lines.add(CommentLine(value, section: section));
            }
          case 'end_of_chorus' ||
              'eoc' ||
              'end_of_verse' ||
              'eov' ||
              'end_of_bridge' ||
              'eob':
            section = null;
            // What follows is something else, also when no line is left empty.
            lines.add(const BlankLine());
          case 'chorus':
            final name = value == null || value.isEmpty ? 'Rit.' : value;
            lines
              ..add(const BlankLine())
              ..add(
                CommentLine(name, section: SongSection.chorus, recalls: true),
              )
              ..add(const BlankLine());
          case 'comment' || 'c' || 'ci' || 'comment_italic':
            if (value != null && value.isNotEmpty) {
              lines.add(CommentLine(value, section: section));
            }
          default:
            break; // Unknown directives are ignored, as the spec allows.
        }
        continue;
      }
      if (line.trim().isEmpty) {
        lines.add(BlankLine(section: section));
        continue;
      }
      if (sectionLabel.hasMatch(line)) {
        lines.add(CommentLine(cleanLabel(line), section: section));
        continue;
      }
      lines.addAll(_labelAndWords(_segments(line), section));
    }

    // Collapse runs of blank lines and trim them at both ends.
    final compact = <SongLine>[];
    for (final l in lines) {
      if (l is BlankLine && (compact.isEmpty || compact.last is BlankLine)) {
        continue;
      }
      compact.add(l);
    }
    while (compact.isNotEmpty && compact.last is BlankLine) {
      compact.removeLast();
    }

    return SongDocument(
      lines: List.unmodifiable(_withSections(compact)),
      title: title,
      artist: artist,
      key: key,
      capo: capo,
      tempo: tempo,
    );
  }

  final List<SongLine> lines;
  final String? title;
  final String? artist;
  final String? key;
  final int? capo;
  final int? tempo;

  Iterable<Chord> get chords sync* {
    for (final line in lines) {
      if (line is LyricLine) {
        for (final s in line.segments) {
          final c = s.parsedChord;
          if (c != null) yield c;
        }
      }
    }
  }

  bool get hasChords => chords.isNotEmpty;

  /// The words of the lines that are sung, by their index: what following the
  /// voice steps through.
  Map<int, String> get sungLines => {
    for (final (i, line) in lines.indexed)
      if (line case LyricLine(hasLyrics: true, :final plainText)) i: plainText,
  };

  /// Lyrics only, for full-text indexing and plain sharing.
  String get plainText => lines
      .map(
        (l) => switch (l) {
          LyricLine() => l.plainText.trimRight(),
          CommentLine() => l.text,
          BlankLine() => '',
        },
      )
      .join('\n')
      .trim();

  static final _directive = RegExp(
    r'^\{\s*([a-zA-Z_]+)\s*(?::\s*(.*?))?\s*\}$',
  );
  static final _inlineChord = RegExp(r'\[([^\]\n]{1,16})\]');

  /// "Rit. Alleluia" is a label and a line of words.
  static List<SongLine> _labelAndWords(
    List<Segment> segments,
    SongSection? section,
  ) {
    final label = inlineSectionLabel(segments.map((s) => s.text).join());
    if (label == null) return [LyricLine(segments, section: section)];
    var skip = label.end;
    final words = <Segment>[];
    for (final s in segments) {
      final cut = skip < s.text.length ? skip : s.text.length;
      skip -= cut;
      // A chord above the label is played on the first word.
      if (cut < s.text.length || s.chord != null) {
        words.add(Segment(s.chord, s.text.substring(cut)));
      }
    }
    return [
      CommentLine(label.label, section: section),
      LyricLine(words, section: section),
    ];
  }

  /// Gives every line its part of the song: the one its label says, or the one
  /// told by the stanzas around.
  static List<SongLine> _withSections(List<SongLine> lines) {
    final blocks = <_Block>[];
    var open = false;
    for (final line in lines) {
      final named = line is CommentLine ? sectionOf(line.text) : null;
      if (line is BlankLine && line.section == null) {
        open = false;
        continue;
      }
      // A label starts a part, also when no line is left empty before it.
      if (!open || (named != null && line.section == null)) {
        blocks.add(_Block(line.section ?? named));
        open = true;
      }
      blocks.last.lines.add(line);
    }

    // A label on its own names what follows, unless it only recalls a chorus
    // already written: "Rit." after every verse.
    var chorusSeen = false;
    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      if (block.isLabel && i + 1 < blocks.length) {
        final next = blocks[i + 1];
        final recall =
            block.section == SongSection.chorus && chorusSeen ||
            block.lines.any((l) => l is CommentLine && l.recalls);
        if (!recall && next.section == null && !next.isNumbered) {
          next
            ..section = block.section
            ..lines.insertAll(0, block.lines);
          blocks.removeAt(i);
          i--;
          continue;
        }
      }
      if (block.section == SongSection.chorus && !block.isLabel) {
        chorusSeen = true;
      }
    }

    final sections = recognizeSections([
      for (final b in blocks) (text: b.text, section: b.section),
    ]);
    return [
      for (final (i, block) in blocks.indexed) ...[
        if (i > 0) const BlankLine(),
        for (final line in block.lines) line.within(sections[i]),
      ],
    ];
  }

  static List<Segment> _segments(String line) {
    final segments = <Segment>[];
    String? pending;
    var cursor = 0;
    for (final m in _inlineChord.allMatches(line)) {
      final text = line.substring(cursor, m.start);
      if (text.isNotEmpty || pending != null) {
        segments.add(Segment(pending, text));
      }
      pending = m.group(1)!.trim();
      cursor = m.end;
    }
    final tail = line.substring(cursor);
    if (tail.isNotEmpty || pending != null) {
      segments.add(Segment(pending, tail));
    }
    return segments;
  }
}

/// Lines with no space between.
class _Block {
  new(this.section);
  SongSection? section;
  final lines = <SongLine>[];

  List<String> get text => [
    for (final line in lines)
      if (line case LyricLine(hasLyrics: true, :final plainText)) plainText,
  ];

  /// Only names a part, with nothing to sing or play.
  bool get isLabel =>
      section != null && lines.every((line) => line is CommentLine);

  bool get isNumbered =>
      text.isNotEmpty && RegExp(r'^\s*\d').hasMatch(text.first);
}
