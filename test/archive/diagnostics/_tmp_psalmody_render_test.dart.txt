import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/content/local_content.dart';
import 'package:engilify/content/models.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/psalmody_screen.dart';
import 'package:engilify/widgets.dart';
import 'package:engilify/content/liturgy_content.dart';
import 'package:engilify/screens/liturgy_screen.dart';

import 'player_test.dart' show loadCairo, host;

/// رندر حقيقي لشاشات الإبصلمودية الجديدة (مش رسم).
void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
  });

  Future<void> shot(WidgetTester tester, Widget w, String name, {Future<void> Function()? after}) async {
    AppState.bgId.value = 'c-navy';
    AppState.baseBgId = 'c-navy';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 300));
    if (after != null) await after();
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('psalmody screens', (tester) async {
    tester.view.physicalSize = const Size(824, 1830);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final mod = ContentRegistry.byId('psalmody');
    final ps01 = mod.entries.firstWhere((e) => e.id == 'ps-01');

    // ١) قايمة الأقسام
    await shot(tester, PsalmodyScreen(module: mod), 'psalmody-list');

    // ١.٢) البحث
    await shot(tester, PsalmodyScreen(module: mod), 'psalmody-search', after: () async {
      await tester.enterText(find.byType(TextField).first, 'ختام');
      await tester.pump(const Duration(milliseconds: 300));
    });

    // ١.٥) يوم مفتوح (الاثنين)
    final days = await buildPsalmodyDays('psalmody');
    final mon = days.firstWhere((d) => d.id == 'mon');
    await shot(tester, PsalmodyDayScreen(day: mon, module: mod), 'psalmody-day');

    // ٢) قايمة الأيام السبعة
    await shot(tester, PsalmodyDaysScreen(module: mod, days: days, todayId: 'sun'), 'psalmody-days');

    // ٣) مدخل مفتوح (أول مقطع من التسبحة السنوية)
    await shot(tester, PsalmodyEntryScreen(entry: ps01), 'psalmody-entry');

    // ٤) دروب داون المقاطع مفتوح
    await shot(tester, PsalmodyEntryScreen(entry: ps01), 'psalmody-entry-dropdown', after: () async {
      await tester.tap(find.byIcon(Icons.expand_more).first);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
    });

    // 7) صف صلاة فيه فقرتين بالظبط: «فقرتان» من غير رقم
    for (final sec in await LiturgyContent.sections(LiturgyContent.sagda)) {
      final hit = sec.pages.length > 1 ? sec.pages.where((pg) => pg.paras.length == 2).toList() : const <LiturgyPage>[];
      if (hit.isNotEmpty) {
        await shot(tester, LiturgySectionScreen(title: sec.title, section: sec), 'liturgy-dual');
        break;
      }
    }

    // 6) مدخل فيه مقطعين بالظبط: المفروض «مقطعان» من غير رقم
    ContentEntry? two;
    for (final e in mod.entries) {
      final secs = await LocalContent.sections('psalmody', e.id) ?? const <ContentSection>[];
      if (secs.length == 2) {
        two = e;
        break;
      }
    }
    if (two != null) await shot(tester, PsalmodyEntryScreen(entry: two), 'psalmody-dual');

    // ٥) شاشة لحن جوّاها (الهوس الأول بعد ٣ مرات التالي)
    await shot(tester, PsalmodyEntryScreen(entry: ps01), 'psalmody-hymn', after: () async {
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('التالي'));
        await tester.pump(const Duration(milliseconds: 250));
      }
    });
  });

  test('pluralCount: المثنى بيلغي الرقم', () {
    expect(pluralCount(2, one: 'فقرة', two: 'فقرتان', few: 'فقرات', many: 'فقرة'), 'فقرتان');
    expect(pluralCount(2, one: 'صفحة', two: 'صفحتان', few: 'صفحات', many: 'صفحة'), 'صفحتان');
    expect(pluralCount(2, one: 'لحن', two: 'لحنان', few: 'ألحان', many: 'لحنًا'), 'لحنان');
    expect(pluralCount(2, one: 'مقطع', two: 'مقطعان', few: 'مقاطع', many: 'مقطعًا'), 'مقطعان');
    expect(pluralCount(1, one: 'فقرة', two: 'فقرتان', few: 'فقرات', many: 'فقرة'), '1 فقرة');
    expect(pluralCount(7, one: 'فقرة', two: 'فقرتان', few: 'فقرات', many: 'فقرة'), '7 فقرات');
  });
}
