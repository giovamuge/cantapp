import 'dart:math' as math;

/// Tells sung phrases from the pauses between them, from loudness alone.
///
/// The floor is the quietest moment of the last few seconds: a strummed
/// guitar or a noisy room becomes the floor, while the gaps between sung
/// lines keep falling back to it, so a voice on top still stands out. A held
/// note does not raise it as long as there are breaths around it. Decisions
/// use a smoothed level, never a single frame.
class VoiceActivity {
  /// The floor is the lowest of these blocks: about 3 seconds.
  static const _blocks = 6;
  static const _blockSeconds = 0.5;

  /// Below this nothing is a voice, however quiet the room.
  ///
  /// Phones give a voice at arm's length little more than this: automatic
  /// gain is off, or it would hide the pauses.
  static const minLevel = 0.0015;

  /// How far above the floor a voice must be: 2.2 times is about 7 dB.
  static const ratio = 2.2;

  final _minima = <double>[];
  double _block = double.infinity;
  double _blockAge = 0;
  double _smooth = 0;

  double get floor {
    var f = _block;
    for (final m in _minima) {
      if (m < f) f = m;
    }
    return f.isFinite ? f : 0;
  }

  double get level => _smooth;

  bool get voiced => _smooth > math.max(minLevel, floor * ratio);

  /// Loudness above the floor, 0 to 1, for a level meter.
  double get meter {
    final over = _smooth / math.max(floor, minLevel / ratio);
    return over <= 1 ? 0 : (math.log(over) / math.log(16)).clamp(0, 1);
  }

  /// Adds a frame lasting [seconds] and returns whether it is voiced.
  bool add(double rms, double seconds) {
    _smooth += (rms - _smooth) * (1 - math.exp(-seconds / 0.12));
    _block = math.min(_block, rms);
    _blockAge += seconds;
    if (_blockAge >= _blockSeconds) {
      _minima.add(_block);
      if (_minima.length > _blocks) _minima.removeAt(0);
      _block = double.infinity;
      _blockAge = 0;
    }
    return voiced;
  }
}

enum FollowPhase { listening, singing }

/// Moves through the sung lines of a song as phrases end.
///
/// A phrase is voice lasting at least [minPhrase]; it ends after
/// [minSilence] of quiet, and then the next line becomes current. A phrase
/// longer than [maxPhrase] also moves on, so a held note or a loud room
/// never stalls the sheet for good. A sound that goes quiet only because the
/// floor caught up with it (a guitar intro) is the room, not a phrase. It
/// never moves backwards by itself and never past the last line: a late line
/// is better than a wrong one.
class PhraseTracker {
  new({required this.lineCount, this.longest = _anyLine, int start = 0})
    : _line = start.clamp(0, math.max(0, lineCount - 1));

  final int lineCount;

  /// The time, in seconds, after which a line is over even if nobody took a
  /// breath.
  final double Function(int line) longest;

  static double _anyLine(int line) => maxPhrase;

  static const minOnset = 0.12;
  static const minPhrase = 0.35;
  static const minSilence = 0.45;
  static const maxPhrase = 12.0;

  int _line;
  FollowPhase _phase = FollowPhase.listening;
  double? _voiceSince;
  double? _quietSince;
  double _phraseStart = 0;
  double _peak = 0;

  int get line => _line;
  FollowPhase get phase => _phase;

  /// Restarts from [line], after the singer moved somewhere else.
  void jumpTo(int line) {
    _line = line.clamp(0, math.max(0, lineCount - 1));
    _phase = FollowPhase.listening;
    _voiceSince = null;
    _quietSince = null;
  }

  /// Feeds one frame taken at [time] seconds, with its smoothed [level].
  /// Returns true when the current line moved on.
  bool add(double time, {required bool voiced, required double level}) {
    switch (_phase) {
      case FollowPhase.listening:
        if (!voiced) {
          _voiceSince = null;
          return false;
        }
        final since = _voiceSince ??= time;
        if (time - since >= minOnset) {
          _phase = FollowPhase.singing;
          _phraseStart = since;
          _quietSince = null;
          _peak = level;
        }
        return false;
      case FollowPhase.singing:
        if (level > _peak) _peak = level;
        if (voiced) {
          _quietSince = null;
        } else {
          _quietSince ??= time;
        }
        final length = (_quietSince ?? time) - _phraseStart;
        final ended =
            _quietSince != null &&
            time - _quietSince! >= minSilence &&
            length >= minPhrase;
        if (ended) {
          _phase = FollowPhase.listening;
          _voiceSince = null;
          // The sound did not drop: the floor rose to it.
          if (level > _peak * 0.6) return false;
          return _advance();
        }
        if (time - _phraseStart >= longest(_line)) {
          _phraseStart = time;
          return _advance();
        }
        // A short burst that died out (a cough, a pick on the strings).
        if (_quietSince != null && time - _quietSince! >= minSilence) {
          _phase = FollowPhase.listening;
          _voiceSince = null;
        }
        return false;
    }
  }

  bool _advance() {
    if (_line >= lineCount - 1) return false;
    _line++;
    return true;
  }
}
