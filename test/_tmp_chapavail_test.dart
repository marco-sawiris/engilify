import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/widgets.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    VideoBackdrop.showDiagnostics = false;
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('chapter availability screens', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    Future<void> shot(String n) async {
      await tester.pump(const Duration(milliseconds: 250));
      tester.takeException();
      await expectLater(
          find.byType(MaterialApp), matchesGoldenFile('chapavail/$n.png'));
    }

    Future<void> page(Widget w) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(w));
        await Future<void>.delayed(const Duration(milliseconds: 1400));
      });
    }

    double scrollExtent() => tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .first
        .position
        .maxScrollExtent;

    final lev = Bible.indexOfBook('اللاويين');
    final psa = Bible.indexOfBook('المزامير');

    // عرض القائمة زي ما هو (للمراجعة بس)
    AppState.setChapterLayout('list');
    await page(ReaderPageScreen(bookIndex: lev, readerName: kReaderNosshyName));
    await shot('a-list');

    // الشبكة: اللاويين ٢٧ إصحاح لازم يبان كله من غير سكرول
    await tester.tap(find.text('شبكة'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(AppState.prefs.getString('chapter_layout'), 'grid');
    await shot('b-grid-lev');
    debugPrint('SCROLL_LEV=${scrollExtent()}');

    // الشبكة في المزامير ١٥٠
    await page(ReaderPageScreen(bookIndex: psa, readerName: kReaderBarsoumName));
    await shot('c-grid-psalms');
    debugPrint('SCROLL_PSA=${scrollExtent()}');
  });
}
