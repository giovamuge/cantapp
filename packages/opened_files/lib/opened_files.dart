/// The files the user opens with the app, from another app or received.
library;

import 'package:flutter/services.dart';

class OpenedFiles {
  const new();

  static const _channel = EventChannel('cantapp/opened_files');

  /// The path of each file, a copy that belongs to the app. The one that
  /// started the app comes first, as soon as somebody listens.
  Stream<String> get paths => _channel.receiveBroadcastStream().cast<String>();
}
