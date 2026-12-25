import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/song_editor/cubit/song_editor_cubit.dart';
import 'package:cantapp/song_editor/widgets/widgets.dart';
import 'package:cantapp/source/source.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoIcons, CupertinoSlidingSegmentedControl;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

/// Corrects a song, with its original in sight, or writes a new one: first the
/// words, then the chords on them.
class SongEditorPage extends StatelessWidget {
  /// Without a [songId] the song is new, and goes to [songbookId] if given.
  const new({this.songId, this.songbookId, super.key});

  final int? songId;
  final int? songbookId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = SongEditorCubit(
        libraryRepository: context.read<LibraryRepository>(),
        songId: songId,
        songbookId: songbookId,
      );
      unawaited(cubit.load());
      return cubit;
    },
    child: const SongEditorView(),
  );
}

enum _Side { words, chords }

class SongEditorView extends StatefulWidget {
  @visibleForTesting
  const new({super.key});

  @override
  State<SongEditorView> createState() => _SongEditorViewState();
}

class _SongEditorViewState extends State<SongEditorView> {
  final _title = TextEditingController();
  final _artist = TextEditingController();
  final _body = ChordTextController();
  late final Listenable _fields = Listenable.merge([_title, _artist, _body]);
  var _dirty = false;
  _Side _side = _Side.words;
  var _originalShown = false;

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _body.dispose();
    super.dispose();
  }

  /// Moving the cursor is not a change.
  void _onEdited() {
    final loaded = context.read<SongEditorCubit>().state;
    final dirty =
        _title.text != loaded.title ||
        _artist.text != loaded.artist ||
        _body.text != loaded.body;
    if (dirty != _dirty) setState(() => _dirty = dirty);
  }

  void _onStatus(BuildContext context, SongEditorState state) {
    final l10n = context.l10n;
    switch (state.status) {
      case SongEditorStatus.titleMissing:
        showMessage(context, l10n.editorTitleMissing);
      case SongEditorStatus.failure:
        showMessage(context, l10n.genericErrorTitle);
      case SongEditorStatus.saved:
        unawaited(HapticFeedback.mediumImpact());
        if (state.addedId case final id?) {
          context.pushReplacement('/song/$id');
        } else {
          Navigator.of(context).pop();
        }
      case SongEditorStatus.editing:
      case SongEditorStatus.saving:
      case SongEditorStatus.loading:
      case SongEditorStatus.notFound:
        break;
    }
  }

  /// Fills the fields once, then listens to what the user changes.
  void _onLoaded(BuildContext context, SongEditorState state) {
    _title.text = state.title;
    _artist.text = state.artist;
    _body.text = state.body;
    _fields.addListener(_onEdited);
  }

  /// Chords that were only proposed are not taken for good.
  bool _checksFirst() {
    if (_body.proposed.isEmpty) return false;
    unawaited(HapticFeedback.lightImpact());
    showMessage(context, context.l10n.editorCheckChords);
    return true;
  }

  void _save() {
    if (_checksFirst()) return;
    unawaited(
      context.read<SongEditorCubit>().save(
        title: _title.text,
        artist: _artist.text,
        body: _body.text,
      ),
    );
  }

  void _show(_Side side) {
    if (_checksFirst()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(HapticFeedback.selectionClick());
    if (side == _Side.chords) {
      // Those typed above the words go on the words.
      final placed = placeWrittenChords(_body.text);
      if (placed != _body.text) _body.text = placed;
    }
    setState(() => _side = side);
  }

  Future<void> _confirmLeave() async {
    final l10n = context.l10n;
    final leave = await confirmAction(
      context,
      title: l10n.editorLeaveTitle,
      message: l10n.editorLeaveMessage,
      confirm: l10n.editorLeaveConfirm,
    );
    // Navigator.pop does not consult canPop.
    if (leave && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SongEditorCubit>().state;
    return MultiBlocListener(
      listeners: [
        BlocListener<SongEditorCubit, SongEditorState>(
          listenWhen: (previous, current) =>
              !previous.isReady && current.isReady,
          listener: _onLoaded,
        ),
        BlocListener<SongEditorCubit, SongEditorState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onStatus,
        ),
      ],
      child: PopScope(
        canPop: !_dirty,
        onPopInvokedWithResult: (didPop, _) =>
            didPop ? null : unawaited(_confirmLeave()),
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _Bar(
                  side: _side,
                  onSide: state.isReady ? _show : null,
                  originalShown: _originalShown,
                  onOriginal: state.originalPage == null
                      ? null
                      : () => setState(() => _originalShown = !_originalShown),
                  onSave: state.isReady ? _save : null,
                ),
                if ((state.songbookId, state.originalPage) case (
                  final songbookId?,
                  final page?,
                ))
                  _OriginalPanel(
                    shown: _originalShown,
                    songbookId: songbookId,
                    page: page,
                  ),
                Expanded(
                  child: switch (state.status) {
                    SongEditorStatus.loading => const Center(child: Progress()),
                    SongEditorStatus.notFound => Center(
                      child: Text(context.l10n.songNotFound),
                    ),
                    _ => AnimatedSwitcher(
                      duration: Motion.of(context, Motion.medium),
                      switchInCurve: Motion.enter,
                      switchOutCurve: Motion.exit,
                      child: switch (_side) {
                        _Side.words => WordsEditor(
                          title: _title,
                          artist: _artist,
                          body: _body,
                        ),
                        _Side.chords => ChordsEditor(body: _body),
                      },
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Close, words or chords, the original and save.
class _Bar extends StatelessWidget {
  const new({
    required this.side,
    required this.onSide,
    required this.originalShown,
    required this.onOriginal,
    required this.onSave,
  });

  final _Side side;
  final ValueChanged<_Side>? onSide;
  final bool originalShown;

  /// Null when the song has no original.
  final VoidCallback? onOriginal;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        spacing: 12,
        children: [
          GlassButton(
            icon: CupertinoIcons.xmark,
            label: l10n.close,
            onTap: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: CupertinoSlidingSegmentedControl<_Side>(
              groupValue: side,
              thumbColor: c.tag,
              backgroundColor: c.text.withValues(alpha: 0.06),
              onValueChanged: (side) {
                if (side != null) onSide?.call(side);
              },
              children: {
                for (final (key, name) in [
                  (_Side.words, l10n.editorWords),
                  (_Side.chords, l10n.editorChords),
                ])
                  key: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.callout.copyWith(
                        fontWeight: FontWeight.w500,
                        color: key == side ? c.tagInk : c.text,
                      ),
                    ),
                  ),
              },
            ),
          ),
          if (onOriginal != null)
            GlassButton(
              icon: originalShown
                  ? CupertinoIcons.doc_text_fill
                  : CupertinoIcons.doc_text,
              label: originalShown
                  ? l10n.editorOriginalHide
                  : l10n.editorOriginalShow,
              color: originalShown ? c.accent : null,
              onTap: onOriginal,
            ),
          GlassButton(
            icon: CupertinoIcons.checkmark,
            label: l10n.save,
            prominent: true,
            onTap: onSave,
          ),
        ],
      ),
    );
  }
}

/// The page the song was read from, above what is being corrected.
class _OriginalPanel extends StatelessWidget {
  const new({
    required this.shown,
    required this.songbookId,
    required this.page,
  });

  final bool shown;
  final int songbookId;
  final int page;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: Motion.of(context, Motion.medium),
    curve: Motion.enter,
    alignment: Alignment.topCenter,
    child: shown
        ? Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                // Less with the keyboard open, which takes its own part.
                height:
                    (MediaQuery.sizeOf(context).height -
                        MediaQuery.viewInsetsOf(context).bottom) *
                    0.36,
                width: double.infinity,
                child: ColoredBox(
                  color: context.colors.card,
                  child: SourceScope(
                    songbookId: songbookId,
                    child: SourceOriginal(page: page),
                  ),
                ),
              ),
            ),
          )
        : const SizedBox(width: double.infinity),
  );
}
