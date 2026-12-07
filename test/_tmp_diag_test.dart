import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/screens/bible_screen.dart';

import 'player_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('diag', (tester) async {
    tester.view.physicalSize = const Size(824, 1830);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    AppState.baseBgId = 'c-navy';
    AppState.lastBook = 'إنجيل يوحنا';
    AppState.lastChapter = 3;
    Plans.build();
    print('PLANS: ${Plans.all.length}');
    print('lastBook=${AppState.lastBook} ch=${AppState.lastChapter}');
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const BibleScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 300));
    print('progress found: ${find.text('تقدمك في الكتاب').evaluate().length}');
    print('plan found: ${find.text('خطة القراءة').evaluate().length}');
    print('last found: ${find.text('متابعة آخر قراءة').evaluate().length}');
  });
}
