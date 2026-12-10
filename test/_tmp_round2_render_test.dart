import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/bookmarks_screen.dart';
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

  testWidgets('round2 survey', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    Future<void> shot(String name, Widget screen) async {
      AppState.bgId.value = 'c-navy';
      AppState.baseBgId = 'c-navy';
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(screen));
        await Future<void>.delayed(const Duration(milliseconds: 1400));
      });
      await tester.pump(const Duration(milliseconds: 300));
      final err = tester.takeException();
      if (err != null) debugPrint('SCREEN FAIL $name: $err');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('port2/$name.png'));
    }

    await shot('r1-agpeya', const AgpeyaScreen());
    await shot('r2-bookmarks', const BookmarksScreen());
  });
}
