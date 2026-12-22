import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/bible_screen.dart';

import 'player_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
    Plans.build();
  });

  testWidgets('section backgrounds', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    Future<void> shot(Widget w, String n) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(w));
        await Future<void>.delayed(const Duration(milliseconds: 2500));
      });
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 500));
        });
      }
      await tester.pump(const Duration(milliseconds: 200));
      debugPrint('SHOT $n exc=${tester.takeException()} texts=${find.byType(Text).evaluate().length}');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('sections/$n.png'));
    }

    // bible unchanged
    await shot(const AgpeyaScreen(), 'agpeya');
  });
}
