/// The letters of a PDF page as they are printed: where they stand, how large
/// and how heavy. pdfrx gives only their boxes, and without weight and size
/// many songbooks cannot be told apart: the chorus is in bold, the title is a
/// little larger.
library;

import 'dart:ffi';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart';
import 'package:pdfrx/pdfrx.dart' show PdfDocument;

import 'package:songbook_reader/src/staves.dart';
import 'package:songbook_reader/src/text_layout.dart';

/// Capital letters are about this much of the size of the font.
const capHeight = 0.7;

/// The letters of a page, from its top, and how the page looks. Hidden are the
/// letters that someone read on a scan and put behind it.
typedef PageLetters = ({
  List<PositionedWord> letters,
  bool isHidden,
  double width,
  double height,
  PageLook look,
});

/// Reads the page at [index] away from the interface.
Future<PageLetters> readGlyphs(PdfDocument document, int index) => document
    .useNativeDocumentHandle((handle) => _readInBackground(handle, index));

/// Apart, so that the closure carries nothing but two numbers.
Future<PageLetters> _readInBackground(int handle, int index) =>
    Isolate.run(() => _read(handle, index));

final _heavy = RegExp('bold|black|heavy|semibold|demi', caseSensitive: false);

typedef _Glyph = ({
  String text,
  int quarter,
  double left,
  double right,
  double x,
  double y,
  double bottom,
  double top,
  double size,
  bool bold,
});

PageLetters _read(int handle, int index) {
  final pdfium = getPdfium();
  final page = pdfium.FPDF_LoadPage(FPDF_DOCUMENT.fromAddress(handle), index);
  if (page == nullptr) {
    return (
      letters: const [],
      isHidden: false,
      width: 1,
      height: 1,
      look: _noLook,
    );
  }
  final look = _look(pdfium, page);
  final rotation = pdfium.FPDFPage_GetRotation(page);
  final edges = using((arena) {
    final box = arena<FS_RECTF>();
    pdfium.FPDF_GetPageBoundingBox(page, box);
    final r = box.ref;
    return (left: r.left, right: r.right, bottom: r.bottom, top: r.top);
  });
  final text = pdfium.FPDFText_LoadPage(page);
  var hidden = 0;
  final glyphs = using((arena) {
    final box = arena<Double>(4);
    final origin = arena<Double>(2);
    final matrix = arena<FS_MATRIX>();
    final name = arena<Uint8>(256);
    final flags = arena<Int>();
    final glyphs = <_Glyph?>[];
    final count = pdfium.FPDFText_CountChars(text);
    for (var i = 0; i < count; i++) {
      final code = pdfium.FPDFText_GetUnicode(text, i);
      // 2 is how PDFium writes a hyphen at the end of a line.
      final char = code == 2 ? '-' : String.fromCharCode(code);
      // Some fonts write their tabs as other control signs.
      if (code < 32 && code != 2 ||
          code == 0xFFFE ||
          char.trim().isEmpty ||
          ownSigns.hasMatch(char)) {
        glyphs.add(null);
        continue;
      }
      pdfium
        ..FPDFText_GetCharBox(text, i, box, box + 1, box + 2, box + 3)
        ..FPDFText_GetCharOrigin(text, i, origin, origin + 1);
      var size = pdfium.FPDFText_GetFontSize(text, i);
      var turns = 0.0;
      if (pdfium.FPDFText_GetMatrix(text, i, matrix) != 0) {
        final m = matrix.ref;
        size *= math.sqrt(m.c * m.c + m.d * m.d);
        // The way the line runs: slanted letters are not turned.
        turns = math.atan2(m.b, m.a) / (math.pi / 2);
      }
      final object = pdfium.FPDFText_GetTextObject(text, i);
      if (object != nullptr &&
          pdfium.FPDFTextObj_GetTextRenderMode(object) ==
              FPDF_TEXT_RENDERMODE.FPDF_TEXTRENDERMODE_INVISIBLE) {
        hidden++;
      }
      final length = pdfium.FPDFText_GetFontInfo(
        text,
        i,
        name.cast(),
        256,
        flags,
      );
      final font = length > 1 && length <= 256
          ? String.fromCharCodes(name.asTypedList(length - 1))
          : '';
      glyphs.add((
        text: char,
        // A little slanted is still straight; -1 is written across.
        quarter: (turns - turns.round()).abs() < 0.2 ? turns.round() % 4 : -1,
        left: box[0],
        right: box[1],
        x: origin[0],
        y: origin[1],
        bottom: box[2],
        top: box[3],
        size: size,
        bold:
            _heavy.hasMatch(font) ||
            pdfium.FPDFText_GetFontWeight(text, i) >= 600,
      ));
    }
    return glyphs;
  });
  pdfium
    ..FPDFText_ClosePage(text)
    ..FPDF_ClosePage(page);

  // Most of the page says which way is up; what is written along the margin
  // is not part of a song.
  final ways = <int, int>{};
  for (final g in glyphs) {
    if (g != null) ways[g.quarter] = (ways[g.quarter] ?? 0) + 1;
  }
  final isHidden = hidden > glyphs.nonNulls.length * 0.5;
  if (ways.isEmpty) {
    return (
      letters: const [],
      isHidden: isHidden,
      width: 1,
      height: 1,
      look: look,
    );
  }
  final up = ways.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  // The top of the page, seen from the way it is written.
  final (start, height) = switch (up) {
    1 => (-edges.right, edges.right - edges.left),
    2 => (edges.bottom, edges.top - edges.bottom),
    3 => (edges.left, edges.right - edges.left),
    _ => (-edges.top, edges.top - edges.bottom),
  };
  final letters = [
    for (final g in glyphs)
      if (g == null)
        const PositionedWord(' ', 0, 0, 0, 0)
      else if (g.quarter == up && g.size > 0.5)
        _upright(g, up, start),
  ];
  return (
    letters: letters,
    isHidden: isHidden,
    width: up.isOdd ? edges.top - edges.bottom : edges.right - edges.left,
    height: height,
    // Written across, the staves are not where the words are.
    look: up == rotation ? look : _noLook,
  );
}

const _noLook = PageLook();

/// Draws the page in grey and looks at it.
PageLook _look(PDFium pdfium, FPDF_PAGE page) {
  final w = pdfium.FPDF_GetPageWidthF(page);
  final h = pdfium.FPDF_GetPageHeightF(page);
  if (w <= 0 || h <= 0) return _noLook;
  const width = staffImageWidth;
  final height = (width * h / w).round();
  if (height < 100 || height > width * 4) return _noLook;
  final bitmap = pdfium.FPDFBitmap_CreateEx(
    width,
    height,
    FPDFBitmap_Gray,
    nullptr,
    0,
  );
  if (bitmap == nullptr) return _noLook;
  try {
    pdfium
      ..FPDFBitmap_FillRect(bitmap, 0, 0, width, height, 0xffffffff)
      ..FPDF_RenderPageBitmap(bitmap, page, 0, 0, width, height, 0, 0);
    final stride = pdfium.FPDFBitmap_GetStride(bitmap);
    return PageLook.of(
      pdfium.FPDFBitmap_GetBuffer(bitmap)
          .cast<Uint8>()
          .asTypedList(stride * height),
      width: width,
      height: height,
      stride: stride,
    );
  } finally {
    pdfium.FPDFBitmap_Destroy(bitmap);
  }
}

/// The box of a letter from its baseline to the height of a capital: the same
/// for "a", "g" and a comma, so that the letters of a line agree.
PositionedWord _upright(_Glyph g, int quarter, double top) {
  final (start, end, y) = switch (quarter) {
    1 => (-g.top, -g.bottom, -g.x),
    2 => (-g.right, -g.left, g.y),
    3 => (g.bottom, g.top, g.x),
    _ => (g.left, g.right, -g.y),
  };
  final height = g.size * capHeight;
  final base = y - top;
  return PositionedWord(
    g.text,
    start,
    base - height,
    end > start ? end : start + g.size * 0.3,
    base,
    bold: g.bold,
  );
}
