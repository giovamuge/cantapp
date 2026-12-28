import 'dart:io';
import 'dart:ui' as ui;

import 'package:page_scanner/page_scanner.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import 'package:songbook_reader/src/pdf_glyphs.dart';
import 'package:songbook_reader/src/photo_words.dart';
import 'package:songbook_reader/src/staves.dart';
import 'package:songbook_reader/src/text_layout.dart';

/// OCR render width: enough for body text, bounded for memory.
const _ocrRenderWidth = 1800;

/// A page with fewer letters than this may have more to see than to read.
const _fullPage = 160;

typedef PageProgress = void Function(int done, int total);

/// The words of a file, line by line, how many pages it has and how those with
/// sheet music look.
typedef ExtractedText = ({
  List<ExtractedLine> lines,
  int pageCount,
  Map<int, PageLook> scores,
});

/// Reads pages natively, on the device.
class SongbookReader {
  const new({this._scanner = const PageScanner()});

  final PageScanner _scanner;

  /// Reads the text of a PDF natively with PDFium, keeping where it stands.
  /// Scanned pages (no text layer) are rendered and recognized on device.
  Future<ExtractedText> readPdf(
    String path, {
    required PageProgress onPage,
    required String tempDir,
  }) async {
    final doc = await PdfDocument.openFile(path);
    try {
      final lines = <ExtractedLine>[];
      final scores = <int, PageLook>{};
      final pages = doc.pages;
      for (var i = 0; i < pages.length; i++) {
        final page = pages[i];
        final read = await _readPage(doc, page, i, tempDir);
        lines.addAll(read.lines);
        if (read.look.staves.isNotEmpty) scores[page.pageNumber] = read.look;
        onPage(i + 1, pages.length);
      }
      return (lines: lines, pageCount: pages.length, scores: scores);
    } finally {
      await doc.dispose();
    }
  }

  Future<({List<ExtractedLine> lines, PageLook look})> _readPage(
    PdfDocument doc,
    PdfPage page,
    int index,
    String tempDir,
  ) async {
    final (:letters, :isHidden, :width, :height, :look) = await readGlyphs(
      doc,
      index,
    );
    final written = layoutPage(
      glyphsToWords(letters),
      page.pageNumber,
      width: width,
      height: height,
      look: look,
    );
    final count = _lettersIn(written);
    if (!isHidden && count >= _fullPage) {
      return (lines: written, look: look);
    }
    // A scan, or a title with the song below as a picture or a score: what can
    // be seen is more than what is written. The text behind a scan was read
    // by something that did not expect chords.
    try {
      final seen = await _ocrPage(page, tempDir, look);
      final enough = isHidden ? count * 0.5 : count * 1.5;
      return (lines: _lettersIn(seen) > enough ? seen : written, look: look);
    } on Exception {
      // What is written is still there.
      if (count == 0 && look.staves.isEmpty) rethrow;
      return (lines: written, look: look);
    }
  }

  static int _lettersIn(List<ExtractedLine> lines) =>
      lines.fold(0, (sum, line) => sum + line.text.replaceAll(' ', '').length);

  Future<List<ExtractedLine>> _ocrPage(
    PdfPage page,
    String tempDir,
    PageLook look,
  ) async {
    final scale = _ocrRenderWidth / page.width;
    final rendered = await page.render(
      fullWidth: page.width * scale,
      fullHeight: page.height * scale,
      backgroundColor: 0xffffffff,
    );
    if (rendered == null) return const [];
    final file = File(p.join(tempDir, 'ocr_page_${page.pageNumber}.png'));
    try {
      final image = await rendered.createImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (png == null) return const [];
      await file.writeAsBytes(png.buffer.asUint8List(), flush: true);
      return await _recognize(
        file.path,
        page.pageNumber,
        scale: scale,
        look: look,
      );
    } finally {
      rendered.dispose();
      if (file.existsSync()) await file.delete();
    }
  }

  /// On-device OCR of a photo or scan.
  Future<ExtractedText> readImage(String path) async {
    final look = await _lookAt(path);
    return (
      lines: await _recognize(path, 1, look: look),
      pageCount: 1,
      scores: {if (look.staves.isNotEmpty) 1: look},
    );
  }

  /// How a photo looks.
  Future<PageLook> _lookAt(String path) async {
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromFilePath(path),
      getTargetSize: (_, _) => const ui.TargetImageSize(width: staffImageWidth),
    );
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    try {
      final data = await image.toByteData();
      return data == null
          ? const PageLook()
          : PageLook.of(
              data.buffer.asUint8List(),
              width: image.width,
              height: image.height,
              stride: image.width * 4,
              step: 4,
            );
    } finally {
      image.dispose();
    }
  }

  /// [scale] is how much the image is larger than the page: sizes must agree
  /// with those of the pages next to it.
  Future<List<ExtractedLine>> _recognize(
    String imagePath,
    int page, {
    required PageLook look,
    double scale = 1,
  }) async {
    var read = await _scanner.readLines(imagePath);
    final turns = turnsOf(read.lines);
    if (turns != 0) read = await _scanner.readLines(imagePath, turns: turns);
    return layoutPage(
      [
        for (final w in levelWords(read))
          PositionedWord(
            w.text,
            w.left / scale,
            w.top / scale,
            w.right / scale,
            w.bottom / scale,
          ),
      ],
      page,
      scanned: true,
      width: read.width / scale,
      height: read.height / scale,
      // Lying on a side, the staves are not where the words are.
      look: turns == 0 ? look : const PageLook(),
    );
  }
}
