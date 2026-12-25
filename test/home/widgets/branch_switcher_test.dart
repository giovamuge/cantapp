import 'package:cantapp/home/home.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget at(int index) => Directionality(
    textDirection: TextDirection.ltr,
    child: BranchSwitcher(
      currentIndex: index,
      children: const [Text('0'), Text('1'), Text('2')],
    ),
  );

  testWidgets('one page is always there in full while tabs change', (
    tester,
  ) async {
    await tester.pumpWidget(at(0));
    for (final to in [2, 0, 1, 0]) {
      await tester.pumpWidget(at(to));
      for (var i = 0; i < 20; i++) {
        final opacities = [
          for (final page in find.byType(Text).evaluate())
            tester
                .widget<FadeTransition>(
                  find.ancestor(
                    of: find.byWidget(page.widget),
                    matching: find.byType(FadeTransition),
                  ),
                )
                .opacity
                .value,
        ];
        expect(opacities, contains(1));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(find.text('$to'), findsOneWidget);
      expect(find.byType(Text), findsOneWidget);
    }
  });
}
