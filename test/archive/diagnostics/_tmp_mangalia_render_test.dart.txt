import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/screens/home_dir_d.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/bible_screen.dart';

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
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('home + mangalia + bible', (tester) async {
    tester.view.physicalSize = const Size(824, 1830);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await shot(tester, const HomeDirD(), 'new-home');
    await shot(tester, const MangaliaScreen(), 'new-mangalia');
    await shot(tester, const BibleScreen(), 'new-bible');
  });
}
