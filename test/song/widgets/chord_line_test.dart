import 'package:cantapp/song/song.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

void main() {
  group(ChordLyricLine, () {
    // The test font: glyphs as wide and as high as its size.
    const style = TextStyle(fontSize: 10, height: 1);

    Future<void> pumpLine(WidgetTester tester, String source) {
      final line = SongDocument.parse(source).lines.single as LyricLine;
      return tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: IntrinsicWidth(
              child: ChordLyricLine(
                cells: line.cells,
                display: const ChordDisplay(
                  shift: 0,
                  notation: Notation.english,
                  preferFlats: false,
                  visible: true,
                ),
                chordStyle: style,
                lyricStyle: style,
                tagStyle: const ChordTagStyle(
                  color: Colors.black,
                  padding: EdgeInsets.zero,
                  radius: 0,
                  gap: 0,
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('wraps between words and reads as a sentence', (tester) async {
      const source = "[G]Santo, santo, [D]santo il Signore Dio dell'universo";
      final semantics = tester.ensureSemantics();

      await pumpLine(tester, source);
      final line = find.byType(ChordLyricLine);
      expect(tester.getSize(line).height, 20);

      tester.view.physicalSize = const Size(200, 800) * 3;
      addTearDown(tester.view.reset);
      await tester.pump();
      // A row with the chords and two of words only, that have no room for any.
      expect(tester.getSize(line).height, 40);
      expect(
        find.bySemanticsLabel(
          "Santo, santo, santo il Signore Dio dell'universo",
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('a wide chord does not push away the words after its own', (
      tester,
    ) async {
      await pumpLine(tester, '[Cmaj7]e la sera');
      // Nine glyphs, as without the chord.
      expect(tester.getSize(find.byType(ChordLyricLine)).width, 90);
    });
  });
}
