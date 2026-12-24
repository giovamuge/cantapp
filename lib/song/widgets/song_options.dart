import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/settings/settings.dart';
import 'package:cantapp/song/cubit/song_cubit.dart';
import 'package:cantapp/song/widgets/sheet_data.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_repository/settings_repository.dart';

/// Key, capo and text size, with the song still visible behind. A song
/// without chords only has the text size.
Future<void> showSongOptions(BuildContext context, {required bool hasChords}) {
  final cubit = context.read<SongCubit>();
  return showAppSheet<void>(
    context,
    title: hasChords ? context.l10n.sheetKeyAndText : context.l10n.sheetText,
    closeIcon: CupertinoIcons.checkmark,
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const _SongOptions()),
  );
}

class _SongOptions extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<SongCubit>();
    final settingsCubit = context.read<SettingsCubit>();
    final SongState(:song, :document) = context.watch<SongCubit>().state;
    final settings = context.watch<SettingsCubit>().state;
    if (song == null || document == null) return const SizedBox.shrink();
    final data = SheetData(song: song, document: document, settings: settings);
    final hasChords = document.hasChords;
    final key = data.soundingKey;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        spacing: 16,
        children: [
          if (hasChords)
            CardGroup(
              children: [
                _Row(
                  label: l10n.sheetKey,
                  value: key != null
                      ? data.formatKey(key)
                      : '${song.transpose > 0 ? '+' : ''}${song.transpose}',
                  onValueTap: song.transpose == 0
                      ? null
                      : () => cubit.setTranspose(0),
                  valueHint: l10n.optionsOriginalKey,
                  control: _Stepper(
                    lessLabel: l10n.optionsKeyDown,
                    moreLabel: l10n.optionsKeyUp,
                    onLess: () => cubit.setTranspose(song.transpose - 1),
                    onMore: () => cubit.setTranspose(song.transpose + 1),
                  ),
                ),
                _Row(
                  label: l10n.optionsCapo,
                  value: song.capo == 0 ? l10n.optionsNoCapo : '${song.capo}',
                  control: _Stepper(
                    lessLabel: l10n.optionsCapoDown,
                    moreLabel: l10n.optionsCapoUp,
                    onLess: song.capo == 0
                        ? null
                        : () => cubit.setCapo(song.capo - 1),
                    onMore: song.capo >= SongCubit.maxCapo
                        ? null
                        : () => cubit.setCapo(song.capo + 1),
                  ),
                ),
              ],
            ),
          CardGroup(
            children: [
              const TextSizeSlider(),
              if (hasChords) ...[
                SettingToggle(
                  label: l10n.optionsShowChords,
                  value: settings.showChords,
                  onChanged: (v) => settingsCubit.setShowChords(showChords: v),
                ),
                SettingToggle(
                  label: l10n.optionsItalianNames,
                  value: settings.notation == Notation.italian,
                  onChanged: (v) => settingsCubit.setNotation(
                    v ? Notation.italian : Notation.english,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.control,
    this.onValueTap,
    this.valueHint,
  });
  final String label;
  final String value;
  final Widget control;
  final VoidCallback? onValueTap;
  final String? valueHint;

  @override
  Widget build(BuildContext context) {
    final tag = KeyTag(value, size: 16);
    return Row(
      children: [
        Expanded(child: Text(label, style: AppText.body)),
        if (onValueTap == null)
          tag
        else
          Pressable(label: '$value. $valueHint', onTap: onValueTap, child: tag),
        const SizedBox(width: 12),
        control,
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const new({
    required this.lessLabel,
    required this.moreLabel,
    required this.onLess,
    required this.onMore,
  });
  final String lessLabel;
  final String moreLabel;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.text.withValues(alpha: 0.07),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: CupertinoIcons.minus,
            label: lessLabel,
            onTap: onLess,
          ),
          SizedBox(
            width: 1,
            height: 20,
            child: ColoredBox(color: c.text.withValues(alpha: 0.14)),
          ),
          _StepButton(
            icon: CupertinoIcons.add,
            label: moreLabel,
            onTap: onMore,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onTap,
    scale: 0.85,
    child: SizedBox(
      width: 48,
      height: 38,
      child: Icon(icon, size: 19, color: context.colors.text),
    ),
  );
}
