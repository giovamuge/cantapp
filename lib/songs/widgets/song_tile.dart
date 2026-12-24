import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songs/widgets/chords_mark.dart';
import 'package:cantapp/songs/widgets/song_actions_sheet.dart';
import 'package:cantapp/songs/widgets/versions_sheet.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// A song among those of the whole library: its title and where it is from.
class SongTile extends StatelessWidget {
  const new({super.key, required this.song, this.trailing, this.onTap});

  final SongSummary song;

  /// In place of the marks of the song.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _Tile(
    song: song,
    from: songOrigin(context, song),
    onTap: onTap ?? () => context.push('/song/${song.id}'),
    onLongPress: () => showSongActions(context, song),
    trailing:
        trailing ??
        SongMarks(favorite: song.favorite, hasChords: song.hasChords),
  );
}

/// Songs with the same title, one row for all of them: touching it shows them.
class VersionsTile extends StatelessWidget {
  const new({super.key, required this.versions});

  final List<SongSummary> versions;

  @override
  Widget build(BuildContext context) {
    void open() => showVersions(context, versions);
    return _Tile(
      song: versions.first,
      from: [
        context.l10n.songVersions(versions.length),
        ...{for (final song in versions) ?song.songbookTitle},
      ].join(', '),
      onTap: open,
      onLongPress: open,
      trailing: SongMarks(
        favorite: versions.any((song) => song.favorite),
        hasChords: versions.any((song) => song.hasChords),
        opens: true,
      ),
    );
  }
}

/// The songbook of a song, its number there and its author.
String songOrigin(BuildContext context, SongSummary song) {
  final l10n = context.l10n;
  final from = [
    ?song.songbookTitle,
    if (song.number case final number?) l10n.songNumberInline(number),
    ?song.artist,
  ];
  return from.isEmpty ? l10n.songWithoutSongbook : from.join(', ');
}

/// What a song is and has, at the end of its row.
class SongMarks extends StatelessWidget {
  const new({
    super.key,
    required this.favorite,
    required this.hasChords,
    this.opens = false,
  });

  final bool favorite;
  final bool hasChords;

  /// Whether touching the row shows more rows. Without the arrow its place is
  /// kept: the marks of all the rows are in one column.
  final bool opens;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: [
      if (favorite)
        Icon(
          CupertinoIcons.star_fill,
          size: 15,
          color: context.colors.accent,
          semanticLabel: context.l10n.songFavorite,
        ),
      if (hasChords) const ChordsMark(),
      SizedBox(
        width: 12,
        child: opens
            ? Icon(
                CupertinoIcons.chevron_forward,
                size: 15,
                color: context.colors.secondary,
              )
            : null,
      ),
    ],
  );
}

class _Tile extends StatelessWidget {
  const new({
    required this.song,
    required this.from,
    required this.onTap,
    required this.onLongPress,
    required this.trailing,
  });

  final SongSummary song;
  final String from;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final Widget trailing;

  static final TextStyle _title = AppText.body.copyWith(
    fontWeight: FontWeight.w500,
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Pressable(
        scale: 0.98,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    _MarkedText(
                      song.title,
                      marks: song.match?.title ?? const [],
                      style: _title,
                    ),
                    Text(
                      from,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.callout.copyWith(
                        color: context.colors.secondary,
                      ),
                    ),
                    if (song.match?.line case final line?)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: _MarkedText(
                          line,
                          marks: song.match!.lineMarks,
                          style: AppText.callout,
                        ),
                      ),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
      const Hairline(indent: 20),
    ],
  );
}

/// One line of text with the words searched marked, as with a highlighter.
class _MarkedText extends StatelessWidget {
  const new(this.text, {required this.marks, required this.style});

  final String text;
  final List<TextMark> marks;
  final TextStyle style;

  /// A long line starts a little before its first mark, or that would be cut.
  static const _before = 18;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    var from = 0;
    if (marks.isNotEmpty && marks.first.start > _before) {
      from = text.indexOf(' ', marks.first.start - _before) + 1;
    }
    final marked = TextStyle(backgroundColor: c.tag, color: c.tagInk);
    final spans = <TextSpan>[];
    var end = from;
    for (final mark in marks) {
      spans
        ..add(TextSpan(text: text.substring(end, mark.start)))
        ..add(
          TextSpan(text: text.substring(mark.start, mark.end), style: marked),
        );
      end = mark.end;
    }
    return Text.rich(
      TextSpan(
        text: from > 0 ? '…' : null,
        children: [
          ...spans,
          TextSpan(text: text.substring(end)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}
