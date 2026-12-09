import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/widgets.dart';

import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    VideoBackdrop.showDiagnostics = false;
    await loadCairo();
    await AppState.init();
    await Bible.load();
    AppState.lastBook = 'إنجيل يوحنا';
    AppState.lastChapter = 3;
    Plans.build();
  });

  testWidgets('bible layout', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    AppState.bgId.value = 'c-navy';
    AppState.baseBgId = 'c-navy';
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(const BibleScreen()));
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(BibleScreen));
      for (final a in const [
        'assets/headers/hdr_bible.jpg',
        'assets/headers/hdr_moses.webp',
        'assets/headers/hdr_john.webp',
        'assets/bg/section_bible.jpg',
      ]) {
        await precacheImage(AssetImage(a), ctx);
      }
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    final err = tester.takeException();
    if (err != null) debugPrint('SCREEN FAIL: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('biblelayout/bible.png'));
  });
}
