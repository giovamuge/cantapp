import 'dart:async';
import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:cantapp/common/common.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/settings/settings.dart';
import 'package:cantapp/song/cubit/song_cubit.dart';
import 'package:cantapp/song/cubit/voice_follow_cubit.dart';
import 'package:cantapp/song/widgets/chord_diagrams.dart';
import 'package:cantapp/song/widgets/score_sliver.dart';
import 'package:cantapp/song/widgets/sheet_controls.dart';
import 'package:cantapp/song/widgets/sheet_data.dart';
import 'package:cantapp/song/widgets/sheet_header.dart';
import 'package:cantapp/song/widgets/sheet_view.dart';
import 'package:cantapp/source/source.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:song_format/song_format.dart';

/// The song of the nearest [SongCubit], playable: scrolls by itself, follows a
/// page-turner pedal or the keyboard, zooms with a pinch, and carries the
/// performance controls.
class SongSheet extends StatefulWidget {
  const new({
    super.key,
    this.controlsVisible = true,
    this.onTap,
    this.onNext,
    this.onPrevious,
  });

  final bool controlsVisible;
  final VoidCallback? onTap;

  /// Called when paging forward past the end (next song of a setlist).
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  @override
  State<SongSheet> createState() => _SongSheetState();
}

class _SongSheetState extends State<SongSheet>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final Ticker _ticker = createTicker(_onTick);
  Duration _lastTick = Duration.zero;

  // Fast-changing state lives in notifiers listened to by the one subtree
  // that shows it: playing redraws the controls only, a pinch the text only.
  final ValueNotifier<bool> _playing = ValueNotifier(false);
  final _liveScale = ValueNotifier<double?>(null);
  final _score = ValueNotifier<ScoreView>(wholeScore);

  // Pinch tracking with raw pointers: does not compete with scrolling.
  final _pointers = <int, Offset>{};
  double? _pinchStartDistance;
  double _pinchStartScale = 1;

  // Following the voice: only the line that changes is painted again.
  final _currentLine = ValueNotifier<int?>(null);
  late final _follow = SheetFollow(current: _currentLine, onPick: _pickLine);
  late final AppLifecycleListener _lifecycle;
  final GlobalKey<State<StatefulWidget>> _viewportKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Never listens in the background.
    _lifecycle = AppLifecycleListener(
      onHide: context.read<VoiceFollowCubit>().stop,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _currentLine.dispose();
    _ticker.dispose();
    _scroll.dispose();
    _playing.dispose();
    _liveScale.dispose();
    _score.dispose();
    super.dispose();
  }

  void _showChord(Chord played, SheetData data) {
    unawaited(HapticFeedback.selectionClick());
    unawaited(
      showChordSheet(
        context,
        chord: played,
        notation: data.notation,
        preferFlats: data.preferFlats,
      ),
    );
  }

  // Autoscroll

  /// Pixels a second at a speed, for words at their normal size.
  static double _pixelsPerSecond(int speed) => 6.0 + speed * 5.0;

  void _togglePlay() {
    unawaited(HapticFeedback.lightImpact());
    if (!_playing.value) unawaited(context.read<VoiceFollowCubit>().stop());
    _playing.value = !_playing.value;
    if (_playing.value) {
      _lastTick = Duration.zero;
      _ticker.start();
    } else {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (!_scroll.hasClients) return;
    final song = context.read<SongCubit>().state.song;
    if (song == null) return;
    final scale =
        _liveScale.value ?? context.read<SettingsCubit>().state.fontScale;
    final position = _scroll.position;
    final next =
        position.pixels +
        _pixelsPerSecond(SheetControls.speedOf(song)) * scale * dt;
    if (next >= position.maxScrollExtent) {
      _scroll.jumpTo(position.maxScrollExtent);
      _ticker.stop();
      _playing.value = false;
      return;
    }
    // Moves the viewport only: no widget is rebuilt while scrolling.
    _scroll.jumpTo(next);
  }

  // Following the voice

  void _toggleFollow() {
    unawaited(HapticFeedback.lightImpact());
    final voice = context.read<VoiceFollowCubit>();
    if (voice.state.isListening) return unawaited(voice.stop());
    final document = context.read<SongCubit>().state.document;
    if (document == null) return;
    if (_playing.value) _togglePlay();
    final viewport = _viewportKey.currentContext?.findRenderObject();
    final atTop = !_scroll.hasClients || _scroll.offset < 40;
    final from = atTop || viewport is! RenderBox
        ? 0
        : _follow.firstVisible(viewport) ?? 0;
    unawaited(voice.start(document.sungLines, fromLine: from));
  }

  void _onVoiceStatus(BuildContext context, VoiceFollowState state) {
    final l10n = context.l10n;
    final document = context.read<SongCubit>().state.document;
    final message = switch (state.status) {
      VoiceFollowStatus.denied => l10n.sheetFollowDenied,
      VoiceFollowStatus.unavailable =>
        document?.sungLines.isEmpty ?? true
            ? l10n.sheetFollowNoLyrics
            : l10n.sheetFollowUnavailable,
      _ => null,
    };
    if (message != null) showMessage(context, message);
  }

  void _pickLine(int line) {
    unawaited(HapticFeedback.selectionClick());
    context.read<VoiceFollowCubit>().restartFrom(line);
  }

  /// Brings the line being sung to eye level; a line not built yet is
  /// reached by an estimated jump first, then revealed exactly.
  void _onVoiceLine(BuildContext context, VoiceFollowState state) {
    final line = _currentLine.value = state.line;
    if (line == null || !_scroll.hasClients) return;
    final duration = Motion.of(context, const Duration(milliseconds: 420));
    if (_follow.reveal(line, duration: duration)) return;
    final total = context.read<SongCubit>().state.document?.lines.length ?? 1;
    final p = _scroll.position;
    _scroll.jumpTo(
      (p.maxScrollExtent * line / total).clamp(
        p.minScrollExtent,
        p.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _currentLine.value == line) {
        _follow.reveal(line, duration: duration);
      }
    });
  }

  // Pedal and keyboard

  void _page(int direction) {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    if (direction > 0 && p.pixels >= p.maxScrollExtent - 1) {
      return widget.onNext?.call();
    }
    if (direction < 0 && p.pixels <= p.minScrollExtent + 1) {
      return widget.onPrevious?.call();
    }
    final target = (p.pixels + direction * p.viewportDimension * 0.85).clamp(
      p.minScrollExtent,
      p.maxScrollExtent,
    );
    _scroll.animateTo(
      target,
      duration: Motion.of(context, const Duration(milliseconds: 280)),
      curve: Motion.enter,
    );
  }

  late final _shortcuts = <ShortcutActivator, VoidCallback>{
    const SingleActivator(LogicalKeyboardKey.pageDown): () => _page(1),
    const SingleActivator(LogicalKeyboardKey.arrowDown): () => _page(1),
    const SingleActivator(LogicalKeyboardKey.arrowRight): () => _page(1),
    const SingleActivator(LogicalKeyboardKey.space): () => _page(1),
    const SingleActivator(LogicalKeyboardKey.pageUp): () => _page(-1),
    const SingleActivator(LogicalKeyboardKey.arrowUp): () => _page(-1),
    const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _page(-1),
    const SingleActivator(LogicalKeyboardKey.enter): _togglePlay,
  };

  // Pinch to zoom

  void _onPointerDown(PointerDownEvent e) {
    _pointers[e.pointer] = e.position;
    if (_pointers.length == 2) {
      _pinchStartDistance = _distance();
      _pinchStartScale = _showsScore
          ? _score.value.scale
          : context.read<SettingsCubit>().state.fontScale;
    }
  }

  void _onPointerMove(PointerMoveEvent e) {
    if (!_pointers.containsKey(e.pointer)) return;
    _pointers[e.pointer] = e.position;
    final start = _pinchStartDistance;
    if (_pointers.length != 2 || start == null || start == 0) return;
    final scale = _pinchStartScale * _distance() / start;
    if (_showsScore) return _zoomScore(scale);
    _liveScale.value = scale.clamp(
      Settings.minFontScale,
      Settings.maxFontScale,
    );
  }

  void _onPointerUp(PointerEvent e) {
    _pointers.remove(e.pointer);
    if (_pointers.length < 2 && _pinchStartDistance != null) {
      _pinchStartDistance = null;
      final scale = _liveScale.value;
      if (scale != null) {
        unawaited(HapticFeedback.selectionClick());
        // On screen at once, so the pinch has nothing left to hold.
        unawaited(context.read<SettingsCubit>().setFontScale(scale));
        _liveScale.value = null;
      }
    }
  }

  // Sheet music

  bool get _showsScore => context.read<SongCubit>().state.showsScore;

  /// Enlarges the score around what is in the middle of the screen.
  void _zoomScore(double wanted) {
    final (scale: old, :side) = _score.value;
    final scale = wanted.clamp(1.0, maxScoreScale);
    if (scale == old || !_scroll.hasClients) return;
    // Nothing was hidden at the sides: it opens from the middle.
    _score.value = (scale: scale, side: old == 1 ? 0.5 : side);
    final p = _scroll.position;
    final middle = p.viewportDimension / 2;
    _scroll.jumpTo(math.max(0, (p.pixels + middle) * scale / old - middle));
  }

  void _moveScore(DragUpdateDetails details) {
    final (:scale, :side) = _score.value;
    if (scale <= 1 || _pointers.length > 1) return;
    final hidden = MediaQuery.sizeOf(context).width * (scale - 1);
    _score.value = (
      scale: scale,
      side: (side - details.delta.dx / hidden).clamp(0.0, 1.0),
    );
  }

  double _distance() {
    final p = _pointers.values.toList();
    return (p[0] - p[1]).distance;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SongCubit>().state;
    final settings = context.watch<SettingsCubit>().state;
    final song = state.song;
    final document = state.document;
    if (song == null || document == null) {
      return Center(
        child: state.status == SongStatus.loading
            ? const Progress()
            : Text(context.l10n.songNotFound),
      );
    }
    final showsScore = state.showsScore;
    final data = SheetData(song: song, document: document, settings: settings);
    final display = ChordDisplay(
      shift: data.shift,
      notation: data.notation,
      preferFlats: data.preferFlats,
      visible: settings.showChords,
    );
    final horizontal = MediaQuery.sizeOf(context).width >= 600 ? 48.0 : 20.0;
    final top = MediaQuery.paddingOf(context).top + pageBarHeight;
    // Room to scroll the last lines up to eye level.
    final tail = MediaQuery.sizeOf(context).height * 0.4;

    return MultiBlocListener(
      listeners: [
        BlocListener<VoiceFollowCubit, VoiceFollowState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onVoiceStatus,
        ),
        BlocListener<VoiceFollowCubit, VoiceFollowState>(
          listenWhen: (previous, current) => previous.line != current.line,
          listener: _onVoiceLine,
        ),
      ],
      child: CallbackShortcuts(
        bindings: _shortcuts,
        child: Focus(
          autofocus: true,
          child: Stack(
            children: [
              Listener(
                onPointerDown: _onPointerDown,
                onPointerMove: _onPointerMove,
                onPointerUp: _onPointerUp,
                onPointerCancel: _onPointerUp,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onTap,
                  onHorizontalDragUpdate: showsScore ? _moveScore : null,
                  child: ValueListenableBuilder(
                    valueListenable: _liveScale,
                    builder: (context, liveScale, _) {
                      final fontScale = liveScale ?? settings.fontScale;
                      return CustomScrollView(
                        key: _viewportKey,
                        controller: _scroll,
                        slivers: [
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              horizontal,
                              top + 6,
                              horizontal,
                              22,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: SheetHeader(data: data),
                            ),
                          ),
                          if (data.showChords && !showsScore)
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                horizontal,
                                0,
                                horizontal,
                                24,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: ChordStrip(
                                  chords: data.playedChords,
                                  notation: data.notation,
                                  preferFlats: data.preferFlats,
                                  onTap: (chord) => _showChord(chord, data),
                                ),
                              ),
                            ),
                          if (showsScore)
                            SourceScope(
                              songbookId: song.songbookId!,
                              child: ScoreSliver(
                                parts: song.score,
                                view: _score,
                                padding: Space.s,
                              ),
                            )
                          else
                            SliverPadding(
                              padding: EdgeInsets.symmetric(
                                horizontal: horizontal,
                              ),
                              sliver: SheetSliver(
                                document: document,
                                display: display,
                                fontScale: fontScale,
                                follow: _follow,
                                onChordTap: (chord) => _showChord(
                                  chord.transpose(data.shift),
                                  data,
                                ),
                              ),
                            ),
                          SliverToBoxAdapter(child: SizedBox(height: tail)),
                        ],
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedOpacity(
                  opacity: widget.controlsVisible ? 1 : 0,
                  duration: Motion.of(context, Motion.medium),
                  child: EdgeFade(
                    height: MediaQuery.paddingOf(context).bottom + 90,
                    bottom: true,
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: Motion.of(context, Motion.medium),
                curve: widget.controlsVisible ? Motion.enter : Motion.exit,
                left: 20,
                right: 20,
                bottom: widget.controlsVisible
                    ? math.max(16, MediaQuery.paddingOf(context).bottom)
                    : -120,
                // Its own layer: the text scrolling below does not repaint it.
                child: RepaintBoundary(
                  child: SheetControls(
                    data: data,
                    isScore: showsScore,
                    playing: _playing,
                    onTogglePlay: _togglePlay,
                    onToggleFollow: _toggleFollow,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
