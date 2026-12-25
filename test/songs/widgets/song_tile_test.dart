import 'package:app_ui/app_ui.dart';
import 'package:cantapp/l10n/l10n.dart';
import 'package:cantapp/songs/songs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget tile({VoidCallback? onTap}) => MaterialApp(
    theme: buildTheme(Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Center(
      child: SongTile(
        song: const SongSummary(
          id: 1,
          title: 'Ponte',
          number: '1',
          songbookTitle: 'Canti',
          artist: 'Autore',
          hasChords: true,
        ),
        onTap: onTap ?? () {},
      ),
    ),
  );

  double widthSeen(WidgetTester tester) {
    final box = tester.renderObject<RenderBox>(find.text('Ponte'));
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    ).height;
  }

  testWidgets('a row stays light: hundreds go by in a scroll', (tester) async {
    await tester.pumpWidget(tile());
    var elements = 0;
    void count(Element element) {
      elements++;
      element.visitChildren(count);
    }

    count(tester.element(find.byType(SongTile)));
    expect(elements, lessThanOrEqualTo(30));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('it gives way under the finger and springs back', (tester) async {
    var taps = 0;
    await tester.pumpWidget(tile(onTap: () => taps++));
    final atRest = widthSeen(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(SongTile)),
    );
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 130));
    expect(widthSeen(tester), lessThan(atRest));
    await finger.up();
    await tester.pumpAndSettle();
    expect(widthSeen(tester), atRest);
    expect(taps, 1);
  });

  testWidgets('the keyboard can press it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(tile(onTap: () => taps++));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 1);
  });
}
