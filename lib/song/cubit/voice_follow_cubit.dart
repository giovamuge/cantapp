import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:voice_repository/voice_repository.dart';

part 'voice_follow_state.dart';

/// Follows the singer through the lines of the song on screen.
class VoiceFollowCubit extends Cubit<VoiceFollowState> {
  new({required this._voiceRepository}) : super(const VoiceFollowState());

  final VoiceRepository _voiceRepository;
  VoiceFollowing? _following;
  StreamSubscription<VoicePosition>? _positions;

  /// Lines of the document that are sung, in order.
  List<int> _sungLines = const [];

  /// Follows [sungLines], the words of the document by line, starting from
  /// [fromLine].
  Future<void> start(Map<int, String> sungLines, {int fromLine = 0}) async {
    if (state.isListening || state.status == VoiceFollowStatus.starting) return;
    // Told again even when it is the same answer as the last time.
    emit(const VoiceFollowState(status: VoiceFollowStatus.starting));
    if (sungLines.isEmpty) return _fail(VoiceFollowStatus.unavailable);
    _sungLines = sungLines.keys.toList();
    final from = _sungIndexAtOrAfter(fromLine);
    try {
      final following = await _voiceRepository.follow(
        lines: sungLines.values.toList(),
        fromLine: from,
      );
      // The user left, or changed their mind, while the system was asking.
      if (isClosed || state.status != VoiceFollowStatus.starting) {
        return await following.stop();
      }
      _following = following;
      emit(
        VoiceFollowState(
          status: VoiceFollowStatus.listening,
          line: _sungLines[from],
        ),
      );
      _positions = following.positions.listen(
        (position) => emit(
          VoiceFollowState(
            status: VoiceFollowStatus.listening,
            line: _sungLines[position.line],
            level: position.level,
          ),
        ),
        onDone: () => emit(const VoiceFollowState()),
      );
    } on VoiceDeniedException {
      _fail(VoiceFollowStatus.denied);
    } on VoiceUnavailableException {
      _fail(VoiceFollowStatus.unavailable);
    }
  }

  /// The singer is on [documentLine]: follow from there.
  void restartFrom(int documentLine) {
    if (!state.isListening) return;
    _following?.jumpTo(_sungIndexAtOrAfter(documentLine));
  }

  Future<void> stop() async {
    if (!state.isListening && state.status != VoiceFollowStatus.starting) {
      return;
    }
    emit(const VoiceFollowState());
    await _release();
  }

  void _fail(VoiceFollowStatus status) {
    if (!isClosed) emit(VoiceFollowState(status: status));
  }

  Future<void> _release() async {
    final following = _following;
    _following = null;
    await _positions?.cancel();
    _positions = null;
    await following?.stop();
  }

  int _sungIndexAtOrAfter(int documentLine) {
    final index = _sungLines.indexWhere((line) => line >= documentLine);
    return index < 0 ? _sungLines.length - 1 : index;
  }

  @override
  Future<void> close() async {
    await _release();
    await super.close();
  }
}
