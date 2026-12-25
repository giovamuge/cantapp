import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/song/widgets/sheet_data.dart';
import 'package:material_ui/material_ui.dart';

/// Title, where the song comes from and, only when they differ from the
/// original, the key and capo it is played with.
class SheetHeader extends StatelessWidget {
  const new({required this.data, super.key});

  final SheetData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final song = data.song;
    final secondary = context.colors.secondary;
    final key = data.soundingKey;
    final from = [
      ?song.songbookTitle,
      if (song.number case final number?) l10n.songNumberInline(number),
    ].join(', ');
    final changed = [
      if (data.document.hasChords) ...[
        if (key != null && song.transpose != 0)
          l10n.sheetKeyValue(data.formatKey(key)),
        if (song.capo > 0) l10n.sheetCapoValue(song.capo),
      ],
    ].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 3,
      children: [
        Semantics(
          header: true,
          child: Text(song.title, style: AppText.largeTitle),
        ),
        if (from.isNotEmpty)
          Text(from, style: AppText.body.copyWith(color: secondary)),
        if (song.artist != null)
          Text(song.artist!, style: AppText.body.copyWith(color: secondary)),
        if (changed.isNotEmpty)
          Text(
            changed,
            style: AppText.body.copyWith(
              color: context.colors.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}
