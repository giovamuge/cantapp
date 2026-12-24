import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/settings/settings.dart';
import 'package:cantapp/song/cubit/song_cubit.dart';
import 'package:cantapp/song/cubit/voice_follow_cubit.dart';
import 'package:cantapp/song/widgets/sheet_data.dart';
import 'package:cantapp/song/widgets/song_options.dart';
import 'package:cantapp/songs/widgets/chords_mark.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Floating controls: key and text on the left, following the voice and
/// scrolling on the right. While the page scrolls, its speed takes the left.
class SheetControls extends StatelessWidget {
  const new({
    required this.data,
    required this.playing,
    required this.onTogglePlay,
    required this.onToggleFollow,
    this.isScore = false,
    super.key,
  });

  /// Speed of a song that never had one, between 1 and 12.
  static const defaultSpeed = 4;

  final SheetData data;
  final ValueListenable<bool> playing;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleFollow;

  /// Sheet music has no text to enlarge or to follow, nor another key.
  final bool isScore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<SongCubit>();
    final hasChords = data.document.hasChords;

    return ValueListenableBuilder(
      valueListenable: playing,
      builder: (context, playing, _) => Row(
        children: [
          Expanded(
            child: Row(
              spacing: 10,
              children: [
                if (playing)
                  _SpeedPill(
                    level: speedOf(data.song),
                    onChanged: cubit.setScrollSpeed,
                  )
                else if (!isScore) ...[
                  Flexible(child: _OptionsPill(hasChords: hasChords)),
                  if (hasChords) const _ChordsButton(),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (!isScore) ...[
            _FollowButton(onPressed: onToggleFollow),
            const SizedBox(width: 10),
          ],
          GlassButton(
            icon: playing
                ? CupertinoIcons.pause_fill
                : CupertinoIcons.play_fill,
            label: playing ? l10n.sheetScrollStop : l10n.sheetScrollStart,
            prominent: true,
            onTap: onTogglePlay,
          ),
        ],
      ),
    );
  }

  /// How fast a song scrolls, as the user counts it.
  static int speedOf(Song song) =>
      song.scrollSpeed <= 0 ? defaultSpeed : song.scrollSpeed;
}

/// Key and text size; only the size when there are no chords to see.
class _OptionsPill extends StatelessWidget {
  const new({required this.hasChords});
  final bool hasChords;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final withKey =
        hasChords &&
        context.select<SettingsCubit, bool>((cubit) => cubit.state.showChords);
    return Pressable(
      label: hasChords ? l10n.sheetKeyAndText : l10n.sheetTextSize,
      onTap: () => showSongOptions(context, hasChords: hasChords),
      child: GlassSurface(
        child: Container(
          height: GlassButton.size,
          constraints: const BoxConstraints(minWidth: GlassButton.size),
          padding: EdgeInsets.symmetric(horizontal: withKey ? 18 : 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              if (withKey)
                Flexible(
                  child: Text(
                    l10n.sheetKey,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body,
                  ),
                ),
              const Icon(CupertinoIcons.textformat_size, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Who only sings reads the words alone: one touch, for every song.
class _ChordsButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final shown = context.select<SettingsCubit, bool>(
      (cubit) => cubit.state.showChords,
    );
    return Pressable(
      scale: 0.9,
      label: shown
          ? context.l10n.sheetHideChords
          : context.l10n.optionsShowChords,
      onTap: () {
        unawaited(HapticFeedback.selectionClick());
        unawaited(
          context.read<SettingsCubit>().setShowChords(showChords: !shown),
        );
      },
      child: SizedBox.square(
        dimension: GlassButton.size,
        child: GlassSurface(
          child: Center(
            child: ExcludeSemantics(
              child: ChordsMark(
                size: 23,
                color: shown ? null : context.colors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeedPill extends StatelessWidget {
  const new({required this.level, required this.onChanged});
  final int level;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SpeedButton(
            icon: CupertinoIcons.minus,
            label: context.l10n.sheetSlower,
            onTap: () => onChanged(level - 1),
          ),
          Semantics(
            label: context.l10n.sheetSpeed(level),
            excludeSemantics: true,
            child: SwapAnimation(
              child: Text(
                '$level',
                key: ValueKey(level),
                style: AppText.headline,
              ),
            ),
          ),
          _SpeedButton(
            icon: CupertinoIcons.add,
            label: context.l10n.sheetFaster,
            onTap: () => onChanged(level + 1),
          ),
        ],
      ),
    );
  }
}

class _SpeedButton extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onTap,
    scale: 0.85,
    child: SizedBox.square(
      dimension: GlassButton.size,
      child: Icon(icon, size: 20),
    ),
  );
}

/// Turns following the voice on and off. While on, a disc behind the icon
/// breathes with the voice: the one widget the level repaints.
class _FollowButton extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final listening = context.select<VoiceFollowCubit, bool>(
      (cubit) => cubit.state.isListening,
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        GlassButton(
          icon: CupertinoIcons.waveform,
          label: listening
              ? context.l10n.sheetFollowStop
              : context.l10n.sheetFollowStart,
          color: listening ? context.colors.accent : null,
          onTap: onPressed,
        ),
        if (listening)
          const IgnorePointer(child: RepaintBoundary(child: _VoiceLevel())),
      ],
    );
  }
}

class _VoiceLevel extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Transform.scale(
    scale:
        0.9 +
        context.select<VoiceFollowCubit, double>((cubit) => cubit.state.level) *
            0.8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.22),
        shape: BoxShape.circle,
      ),
      child: const SizedBox.square(dimension: 26),
    ),
  );
}
