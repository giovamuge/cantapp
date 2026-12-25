/// Why the voice cannot be followed.
sealed class VoiceException implements Exception {
  const new();
}

/// The user does not allow the microphone.
final class VoiceDeniedException extends VoiceException {
  const new();
}

/// There is no microphone, or another app is using it.
final class VoiceUnavailableException extends VoiceException {
  const new();
}
