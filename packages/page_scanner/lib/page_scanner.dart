/// Paper pages into the app, with what the system offers: its document camera
/// and its text recognition.
library;

import 'package:flutter/services.dart';

enum PageScanError { cameraDenied, failed }

class PageScanException implements Exception {
  const new(this.error);
  final PageScanError error;
}

/// A word read on an image, with its box in pixels.
class ReadWord {
  const new(this.text, this.left, this.top, this.right, this.bottom);
  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;
}

/// Edges, perspective and light are corrected by the system; everything
/// stays on the device.
class PageScanner {
  const new();

  static const _channel = MethodChannel('cantapp/page_scanner');

  /// False on simulators and on devices without a suitable camera.
  Future<bool> isSupported() async {
    try {
      return await _channel.invokeMethod<bool>('isSupported') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens the camera. The path of a temporary PDF, or null if cancelled.
  Future<String?> scan() => _call('scan');

  /// Makes the photos the pages of a temporary PDF, in the given order.
  Future<String?> photosToPdf(List<String> paths) =>
      _call('photosToPdf', paths);

  /// Reads the printed words of an image, on the device.
  Future<List<ReadWord>> readWords(String imagePath) async {
    try {
      final words = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'readWords',
        imagePath,
      );
      return [
        for (final w in words ?? const <Map<Object?, Object?>>[])
          ReadWord(
            w['text']! as String,
            w['left']! as double,
            w['top']! as double,
            w['right']! as double,
            w['bottom']! as double,
          ),
      ];
    } on PlatformException {
      throw const PageScanException(PageScanError.failed);
    }
  }

  Future<String?> _call(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<String>(method, arguments);
    } on PlatformException catch (e) {
      throw PageScanException(
        e.code == 'denied' ? PageScanError.cameraDenied : PageScanError.failed,
      );
    } on MissingPluginException {
      throw const PageScanException(PageScanError.failed);
    }
  }
}
