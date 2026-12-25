import 'package:app_ui/app_ui.dart';
import 'package:cantapp/song_editor/song_editor.dart';
import 'package:cantapp/song_editor/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:song_format/song_format.dart';

import '../../helpers/helpers.dart';

const _song = '[Do]Ci vediamo sul [Sol]ponte\n\nTi saluto dal monte';

void main() {
  group(ChordTextController, () {
    late ChordTextController body;
    setUp(() => body = ChordTextController()..text = _song);
    tearDown(() => body.dispose());

    test('proposes chords, that can be thrown away', () {
      body.propose();
      expect(body.text, endsWith('[Do]Ti saluto dal [Sol]monte'));
      expect(body.proposed, hasLength(2));
      body.discardProposed();
      expect(body.text, _song);
      expect(body.proposed, isEmpty);
    });

    test('throws away also those after the last word', () {
      body
        ..text = '[Do]Una riga qui [Sol]\n\nAltra riga qui'
        ..propose()
        ..discardProposed();
      expect(body.text, '[Do]Una riga qui [Sol]\n\nAltra riga qui');
    });

    test('what the user changes is kept, the others follow it', () {
      body.propose();
      final word = sourceLines(body.text).last.words
          .firstWhere((word) => word.chord != null);
      body.place(word, 'La-7');
      expect(body.proposed, hasLength(1));
      expect(body.text.substring(body.proposed.single), '[Sol]monte');
      body.discardProposed();
      expect(body.text, endsWith('[La-7]Ti saluto dal monte'));
    });
  });

  testWidgets('the wand fills in the chords, the user confirms them', (
    tester,
  ) async {
    final body = ChordTextController()..text = _song;
    addTearDown(body.dispose);
    await tester.pumpApp(Scaffold(body: ChordsEditor(body: body)));
    await tester.pump(const Duration(seconds: 1));

    // A line without chords has no room for them.
    double height(String word) => tester
        .getSize(
          find
              .ancestor(of: find.text(word), matching: find.byType(Pressable))
              .first,
        )
        .height;
    expect(height('saluto'), lessThan(height('vediamo')));

    await tester.tap(find.text('Completa gli accordi'));
    await tester.pump(const Duration(seconds: 1));
    expect(
      tester.widgetList<KeyTag>(find.byType(KeyTag)).map((t) => t.proposed),
      [false, false, true, true],
    );
    await tester.tap(find.text('Conferma 2 accordi'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(body.proposed, isEmpty);
    expect(find.byType(KeyTag), findsNWidgets(4));
    expect(find.text('Completa gli accordi'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });
}
