import 'package:cantapp/song/widgets/sheet_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

import '../../helpers/helpers.dart';

void main() {
  Future<void> pumpSheet(WidgetTester tester, String body) => tester.pumpApp(
    Scaffold(
      body: CustomScrollView(
        slivers: [
          SheetSliver(
            document: SongDocument.parse(body),
            display: const ChordDisplay(
              shift: 0,
              notation: Notation.italian,
              preferFlats: false,
              visible: true,
            ),
            fontScale: 1,
          ),
        ],
      ),
    ),
  );

  testWidgets('verses are apart and the chorus is set back', (tester) async {
    await pumpSheet(
      tester,
      'Prima riga\nseconda riga\n\nRit. Alleluia\namen\n\nTerza riga',
    );
    Rect at(String text) => tester.getRect(find.text(text));

    final line = at('seconda riga').top - at('Prima riga').bottom;
    final stanza = at('Rit.').top - at('seconda riga').bottom;
    expect(stanza, greaterThan(line * 4));

    expect(at('Alleluia').left, at('amen').left);
    expect(at('Alleluia').left, greaterThan(at('Prima riga').left + 12));
    expect(at('Terza riga').left, at('Prima riga').left);
  });

  testWidgets('a chorus without a name gets one', (tester) async {
    await pumpSheet(
      tester,
      'Prima strofa\n\nAlleluia al Signore\n\nAltra strofa\n\n'
      'Alleluia al Signore',
    );
    expect(find.text('Ritornello'), findsNWidgets(2));
  });
}
