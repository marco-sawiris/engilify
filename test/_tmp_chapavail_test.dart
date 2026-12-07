import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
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

    final lev = Bible.indexOfBook('اللاويين');
    final psa = Bible.indexOfBook('المزامير');

    // 1) عرض القائمة بعد التعديل: من غير سطر اسم القارئ، «مش متاح» شيب واضح
    AppState.setChapterLayout('list');
    await page(ReaderPageScreen(bookIndex: lev, readerName: kReaderNosshyName));
    await shot('a-list');

    // 2) نفس السفر بعرض الشبكة: بالضغط على «شبكة» زي المستخدم
    await tester.tap(find.text('شبكة'));
    await tester.pump(const Duration(milliseconds: 400));
    await shot('b-grid');
    // الاختيار اتحفظ فعلًا؟
    expect(AppState.prefs.getString('chapter_layout'), 'grid');

    // 3) الشبكة في أطول سفر: المزامير ١٥٠ إصحاح مع برسوم (١-٥١ متاح).
    // الصفحة بتفتح على الشبكة من غير ما نغيّر حاجة = الاختيار محفوظ.
    await page(ReaderPageScreen(bookIndex: psa, readerName: kReaderBarsoumName));
    expect(AppState.chapterLayout.value, 'grid');
    await shot('c-grid-psalms');

    // 4) آخر المزامير بعد التمرير: نتأكد إن الشبكة بتتمرر لآخر إصحاح
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.pump(const Duration(milliseconds: 400));
    await shot('d-grid-psalms-end');

    // 5) شاشة إصحاح مالوش صوت زي ما هي
    await page(const ReaderScreen(
      bookIndex: 2,
      chapter: 6,
      missingAudioReader: kReaderNosshyName,
    ));
    await shot('e-no-audio');

    // 6) شاشة أسفار العهد القديم: نتأكد إن زرار «قائمة/شبكة» القديم زي ما هو
    await page(BookListScreen(ot: true, reader: kReaderNosshyName));
    await shot('f-books-toggle');
  });
}
