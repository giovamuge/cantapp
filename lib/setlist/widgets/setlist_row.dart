import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songs/songs.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

/// A song of a setlist: played, to be played next or later on. While editing
/// it can be taken out or dragged elsewhere.
class SetlistRow extends StatefulWidget {
  const new({
    required this.item,
    required this.index,
    required this.isPlace,
    required this.isLast,
    required this.editing,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  final SetlistItem item;
  final int index;

  /// Whether the setlist goes on from here.
  final bool isPlace;
  final bool isLast;
  final bool editing;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  State<SetlistRow> createState() => _SetlistRowState();
}

class _SetlistRowState extends State<SetlistRow> {
  static const _side = 46.0;

  /// The row closes first, then the song goes.
  bool _leaving = false;

  void _remove() {
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _leaving = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final SetlistRow(:item, :index, :isPlace, :isLast, :editing, :onTap) =
        widget;
    final song = item.song;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Row(
        children: [
          const SizedBox(width: 8),
          SizedBox.square(
            dimension: _side,
            child: SwapAnimation(
              child: editing
                  ? Pressable(
                      key: const ValueKey(#remove),
                      haptic: false,
                      label: context.l10n.setlistRemoveSong(song.title),
                      scale: 0.85,
                      onTap: _leaving ? null : _remove,
                      child: Icon(
                        CupertinoIcons.minus_circle_fill,
                        size: 24,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    )
                  : Center(
                      key: ValueKey((item.played, isPlace)),
                      child: _mark(context),
                    ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                song.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: isPlace
                    ? AppText.headline.copyWith(fontSize: 19)
                    : AppText.body.copyWith(
                        color: item.played ? c.secondary : c.text,
                      ),
              ),
            ),
          ),
          if (editing)
            ReorderableDragStartListener(
              index: index,
              child: SizedBox.square(
                dimension: _side,
                child: Icon(
                  CupertinoIcons.line_horizontal_3,
                  color: c.secondary,
                  semanticLabel: context.l10n.setlistMoveSong(song.title),
                ),
              ),
            )
          else if (song.hasChords)
            const Padding(
              padding: EdgeInsets.only(left: 12, right: 12),
              child: ChordsMark(),
            ),
          const SizedBox(width: 8),
        ],
      ),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (editing)
          row
        else
          Pressable(
            scale: 0.98,
            onTap: onTap,
            onLongPress: () => showSongActions(context, song),
            child: row,
          ),
        if (!isLast) const Hairline(indent: 60, endIndent: 16),
      ],
    );
    final duration = Motion.of(context, Motion.medium);
    return ClipRect(
      child: AnimatedAlign(
        alignment: Alignment.topCenter,
        heightFactor: _leaving ? 0 : 1,
        duration: duration,
        curve: Motion.enter,
        onEnd: widget.onRemove,
        child: AnimatedOpacity(
          opacity: _leaving ? 0 : 1,
          duration: duration,
          child: content,
        ),
      ),
    );
  }

  Widget _mark(BuildContext context) {
    final SetlistRow(:item, :index, :isPlace) = widget;
    if (item.played) {
      return Icon(
        CupertinoIcons.checkmark,
        size: 20,
        color: context.colors.secondary,
        semanticLabel: context.l10n.setlistPlayed,
      );
    }
    final number = Text(
      '${index + 1}',
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
      style: AppText.headline.copyWith(
        color: isPlace ? AppColors.ink : context.colors.text,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    if (!isPlace) return number;
    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: AppColors.brand,
        shape: CircleBorder(),
      ),
      child: SizedBox.square(dimension: 34, child: Center(child: number)),
    );
  }
}
