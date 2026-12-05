import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/psalmody_screen.dart';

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

    // ١.٥) يوم مفتوح (الاثنين)
    final days = await buildPsalmodyDays('psalmody');
    final mon = days.firstWhere((d) => d.id == 'mon');
    await shot(tester, PsalmodyDayScreen(day: mon, module: mod), 'psalmody-day');

    // ٢) دروب داون الأقسام مفتوح
    await shot(tester, PsalmodyScreen(module: mod), 'psalmody-list-dropdown', after: () async {
      await tester.tap(find.text('روح للقسم'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
    });

    // ٣) مدخل مفتوح (أول مقطع من التسبحة السنوية)
    await shot(tester, PsalmodyEntryScreen(entry: ps01), 'psalmody-entry');

    // ٤) دروب داون المقاطع مفتوح
    await shot(tester, PsalmodyEntryScreen(entry: ps01), 'psalmody-entry-dropdown', after: () async {
      await tester.tap(find.byIcon(Icons.expand_more).first);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
    });

    // ٥) شاشة لحن جوّاها (الهوس الأول بعد ٣ مرات التالي)
    await shot(tester, PsalmodyEntryScreen(entry: ps01), 'psalmody-hymn', after: () async {
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('التالي'));
        await tester.pump(const Duration(milliseconds: 250));
      }
    });
  });
}
