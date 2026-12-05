import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/liturgy_content.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/screens/liturgy_screen.dart';
import 'package:engilify/screens/mangalia_screen.dart';

import 'player_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
    AppState.lastBook = 'إنجيل يوحنا';
    AppState.lastChapter = 3;
    Plans.build();
  });

  Future<void> shot(WidgetTester tester, Widget w, String name) async {
    AppState.bgId.value = 'c-navy';
    AppState.baseBgId = 'c-navy';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
    }
    await tester.pump(const Duration(milliseconds: 200));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('liturgy screens', (tester) async {
    tester.view.physicalSize = const Size(824, 1830);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final day = await LiturgyContent.sections('assets/local_content/holy_week/day_08.json');
    final onePage = LiturgySection(
      id: 'one',
      title: 'صفحة',
      pages: [day.first.pages.first],
    );

    await shot(tester, const MangaliaScreen(), 'new-mangalia');
    await shot(tester, const DallalScreen(), 'dallal-days');
    await shot(tester, LiturgySectionScreen(title: 'جمعة الآلام', section: day.first), 'dallal-pages');
    await shot(tester, LiturgyTextScreen(title: 'جمعة الآلام', pages: onePage.pages, start: 0), 'dallal-text');
    await shot(
      tester,
      const LiturgyGroupScreen(
        title: 'الخولاجي',
        refs: [
          LiturgyRef.entry('رفع بخور عشية وباكر', 'الخولاجي', 'kh-vespers'),
          LiturgyRef.entry('مردات خدمة الشماس', 'الخولاجي', 'kh-maradat'),
          LiturgyRef.doc('لقان عيد الرسل', 'اللقانات الثلاثة', LiturgyContent.lakan, 0),
          LiturgyRef.doc('لقان خميس العهد', 'اللقانات الثلاثة', LiturgyContent.lakan, 1),
          LiturgyRef.doc('لقان عيد الغطاس', 'اللقانات الثلاثة', LiturgyContent.lakan, 2),
          LiturgyRef.entry('صلاة القنديل', 'الخولاجي', 'kh-qandil'),
        ],
      ),
      'kholagy-group',
    );
    await shot(tester, const LiturgyDocScreen(title: 'صلاة السجدة', asset: LiturgyContent.sagda), 'sagda-sections');
  });
}
