/// Paper pages into the app, with what the system offers: its document camera
/// and its text recognition.
library;

import 'package:flutter/services.dart';

enum PageScanError { cameraDenied, failed }

class PageScanException implements Exception {
  const new(this.error);
  final PageScanError error;
}

/// A point of an image, in pixels from its top left corner.
typedef ReadPoint = ({double x, double y});

/// A line read on an image: the corners of its box, that leans as the line
/// does, and its words with where they start and end from the left.
class ReadLine {
  const new({
    required this.topLeft,
    required this.topRight,
    required this.bottomRight,
    required this.bottomLeft,
    required this.words,
  });

  final ReadPoint topLeft;
  final ReadPoint topRight;
  final ReadPoint bottomRight;
  final ReadPoint bottomLeft;
  final List<({String text, double left, double right})> words;
}

/// What is written on an image, and its size in pixels.
typedef ReadImage = ({double width, double height, List<ReadLine> lines});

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

  /// Reads the printed lines of an image, on the device. An image lying on a
  /// side is first set upright: [turns] is how many quarters clockwise it is
  /// turned.
  Future<ReadImage> readLines(String imagePath, {int turns = 0}) async {
    try {
      final read = (await _channel.invokeMapMethod<String, Object?>(
        'readLines',
        {'path': imagePath, 'turns': turns},
      ))!;
      return (
        width: read['width']! as double,
        height: read['height']! as double,
        lines: [
          for (final line in read['lines']! as List<Object?>)
            _line(line! as Map<Object?, Object?>),
        ],
      );
    } on PlatformException {
      throw const PageScanException(PageScanError.failed);
    }
  }

  static ReadLine _line(Map<Object?, Object?> line) {
    final corners = (line['corners']! as List<Object?>).cast<double>();
    ReadPoint corner(int i) => (x: corners[i * 2], y: corners[i * 2 + 1]);
    return ReadLine(
      topLeft: corner(0),
      topRight: corner(1),
      bottomRight: corner(2),
      bottomLeft: corner(3),
      words: [
        for (final word in line['words']! as List<Object?>)
          if (word case {
            'text': final String text,
            'left': final double left,
            'right': final double right,
          })
            (text: text, left: left, right: right),
      ],
    );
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
