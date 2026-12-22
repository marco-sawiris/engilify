import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/splash_bible_page.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('bible page shots', (tester) async {
    final psalms =
        Bible.books.firstWhere((b) => b.name == 'المزامير').chapters[118];
    final verses = <({int n, String t})>[
      for (var i = 100; i <= 112; i++) (n: i, t: psalms[i - 1]),
    ];
    Future<void> shot(int w, int h, String name) async {
      tester.view.physicalSize = Size(w.toDouble(), h.toDouble());
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(SizedBox(
          width: w.toDouble(),
          height: h.toDouble(),
          child: BiblePage(
            book: 'المزامير',
            chapter: 'المزمور ١١٩',
            verses: verses,
            highlight: 105,
          ),
        )));
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pump(const Duration(milliseconds: 200));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('biblepage/$name.png'));
    }

    await shot(900, 2480, 'page-a');
    await shot(900, 1543, 'page-b');
    await shot(900, 1915, 'page-b2');
    tester.view.reset();
  });
}
