/// Native microphone analysis for following a singer.
///
/// The platform side captures the microphone, reduces each ~50 ms hop to two
/// numbers and, where the system can do it on the device, tells the words it
/// hears. Samples never cross the bridge and nothing is recorded.
library;

import 'dart:typed_data';

import 'package:flutter/services.dart';

/// One analysis hop: when it was taken (seconds, monotonic clock), its
/// loudness (RMS, 0..1) and its zero-crossing rate (0..1).
typedef VoiceFrame = ({double time, double rms, double zcr});

enum VoiceStart { started, denied, unavailable }

class VoiceInput {
  const new();

  static const _methods = MethodChannel('cantapp/voice');
  static const _frames = EventChannel('cantapp/voice/frames');
  static const _words = EventChannel('cantapp/voice/words');

  /// Frames while capture runs. Listen before [start]; cancelling the
  /// subscription also stops the microphone.
  Stream<VoiceFrame> get frames =>
      _frames.receiveBroadcastStream().map((event) {
        final f = event as Float64List;
        return (time: f[0], rms: f[1], zcr: f[2]);
      });

  /// What is heard since the last pause, again and again as more is
  /// understood. An empty text says that the system has started to listen for
  /// words; where it cannot, nothing ever comes.
  Stream<String> get words =>
      _words.receiveBroadcastStream().map((event) => event as String);

  /// Asks for the microphone the first time, then starts capturing. [lines]
  /// are the words that will be sung: they are recognized more easily.
  Future<VoiceStart> start({List<String> lines = const []}) async {
    try {
      final status = await _methods.invokeMethod<String>('start', {
        'lines': lines,
      });
      return VoiceStart.values.asNameMap()[status] ?? VoiceStart.unavailable;
    } on MissingPluginException {
      return VoiceStart.unavailable;
    } on PlatformException {
      return VoiceStart.unavailable;
    }
  }

  Future<void> stop() async {
    try {
      await _methods.invokeMethod<void>('stop');
    } on MissingPluginException {
      // No native side (tests, desktop): nothing to stop.
    }
  }
}
