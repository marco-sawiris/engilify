import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/widgets/library_items.dart';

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

  testWidgets('row styles', (tester) async {
    tester.view.physicalSize = const Size(824, 1830);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    for (final st in [GlossStyle.flat, GlossStyle.frost, GlossStyle.gradient]) {
      kGlossStyle = st;
      await shot(tester, const MangaliaScreen(), 'rows-${st.name}');
    }
  });
}
