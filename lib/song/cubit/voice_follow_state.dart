part of 'voice_follow_cubit.dart';

enum VoiceFollowStatus { off, starting, listening, denied, unavailable }

final class VoiceFollowState extends Equatable {
  const new({this.status = VoiceFollowStatus.off, this.line, this.level = 0});

  final VoiceFollowStatus status;

  /// The line of the document being sung, null while not following.
  final int? line;

  /// Voice above the room, 0 to 1.
  final double level;

  bool get isListening => status == VoiceFollowStatus.listening;

  @override
  List<Object?> get props => [status, line, level];
}
