import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:voice_input/voice_input.dart';
import 'package:voice_repository/src/lyrics_tracker.dart';
import 'package:voice_repository/src/phrase_tracker.dart';

/// Where the singer is, a few times a second.
class VoicePosition extends Equatable {
  const new({required this.line, this.level = 0});

  /// Index of the line being sung, among those that are sung.
  final int line;

  /// Voice above the room, 0 to 1.
  final double level;

  @override
  List<Object> get props => [line, level];
}

/// One singer followed through one song, until [stop].
///
/// The words that are heard say where the singer is. While none is understood,
/// or where the system cannot tell words, phrases are counted by the breaths
/// between them.
class VoiceFollowing {
  new({
    required Stream<VoiceFrame> frames,
    required Stream<String> words,
    required List<String> lines,
    required int fromLine,
    required this._onStop,
  }) : _lyrics = LyricsTracker(lines, start: fromLine),
       _phrases = PhraseTracker(
         lineCount: lines.length,
         start: fromLine,
         longest: (line) => (lines[line].length * _secondsPerLetter).clamp(
           4,
           PhraseTracker.maxPhrase,
         ),
       ) {
    _frames = frames.listen(_onFrame);
    _words = words.listen(_onWords);
  }

  /// A slow song, and half as much again.
  static const _secondsPerLetter = 0.22;

  /// Without a word understood for this long, the breaths are counted.
  static const _patience = 8.0;

  final LyricsTracker _lyrics;
  final PhraseTracker _phrases;
  final Future<void> Function() _onStop;
  final _activity = VoiceActivity();
  final _positions = StreamController<VoicePosition>();
  late final StreamSubscription<VoiceFrame> _frames;
  late final StreamSubscription<String> _words;

  /// When a word was last understood, null if words are not heard at all.
  double? _understood;
  double? _lastTime;

  /// The line being sung and the level of the voice; done after [stop].
  Stream<VoicePosition> get positions => _positions.stream;

  /// The singer is on [line]: follow from there.
  void jumpTo(int line) {
    if (_positions.isClosed) return;
    _lyrics.jumpTo(line);
    _phrases.jumpTo(line);
    _emit();
  }

  /// Turns the microphone off.
  Future<void> stop() async {
    if (_positions.isClosed) return;
    unawaited(_positions.close());
    await _words.cancel();
    await _frames.cancel();
    await _onStop();
  }

  void _onFrame(VoiceFrame frame) {
    if (_positions.isClosed) return;
    final last = _lastTime;
    final elapsed = last == null ? 0.05 : (frame.time - last).clamp(0.0, 0.5);
    _lastTime = frame.time;
    final voiced = _activity.add(frame.rms, elapsed);
    final understood = _understood;
    if (understood == null || frame.time - understood > _patience) {
      final moved = _phrases.add(
        frame.time,
        voiced: voiced,
        level: _activity.level,
      );
      if (moved) _lyrics.jumpTo(_phrases.line);
    }
    _emit();
  }

  /// [words] is everything heard since the last pause, corrected as more is
  /// understood; empty when the system starts to listen.
  void _onWords(String words) {
    if (_positions.isClosed) return;
    if (words.isEmpty) {
      _understood ??= _lastTime ?? 0;
      return;
    }
    if (!_lyrics.hear(words)) return;
    _understood = _lastTime ?? 0;
    if (_phrases.line != _lyrics.line) _phrases.jumpTo(_lyrics.line);
    _emit();
  }

  void _emit() =>
      _positions.add(VoicePosition(line: _lyrics.line, level: _activity.meter));
}
