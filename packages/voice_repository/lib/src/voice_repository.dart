import 'package:voice_input/voice_input.dart';
import 'package:voice_repository/src/voice_exception.dart';
import 'package:voice_repository/src/voice_following.dart';

/// Follows a singer through the sung lines of a song.
///
/// The microphone and the recognition of the words run on the device: nothing
/// is recorded and nothing leaves it.
class VoiceRepository {
  new({required this._voiceInput});

  final VoiceInput _voiceInput;
  VoiceFollowing? _current;

  /// Turns the microphone on and follows [lines], those that are sung, from
  /// [fromLine].
  /// There is one microphone: whoever was being followed is let go.
  ///
  /// Throws:
  /// * [VoiceDeniedException] when the user does not allow the microphone.
  /// * [VoiceUnavailableException] when there is no microphone to use.
  Future<VoiceFollowing> follow({
    required List<String> lines,
    int fromLine = 0,
  }) async {
    await _current?.stop();
    // The frames are listened to before the start: none is lost.
    late final VoiceFollowing following;
    following = VoiceFollowing(
      frames: _voiceInput.frames,
      words: _voiceInput.words,
      lines: lines,
      fromLine: fromLine,
      onStop: () async {
        if (identical(_current, following)) _current = null;
        await _voiceInput.stop();
      },
    );
    _current = following;
    final status = await _voiceInput.start(lines: lines);
    if (status == VoiceStart.started) return following;
    await following.stop();
    throw status == VoiceStart.denied
        ? const VoiceDeniedException()
        : const VoiceUnavailableException();
  }
}
