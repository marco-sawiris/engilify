import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
import 'package:engilify/bible.dart';
import '_sweep.dart' show loadFonts;

void main() {
  for (final trail in [true, false]) {
    testWidgets('options sheet tall trail=$trail', (t) async {
      t.view.physicalSize = const Size(1200, 3400);
      t.view.devicePixelRatio = 2.0;
      addTearDown(t.view.reset);
      await t.runAsync(() async {
        await loadFonts();
        SharedPreferences.setMockInitialValues(
            {'bg_v3': 'c-white', 'sync_trail': trail});
        await AppState.init();
        await Bible.load();
      });
      await t.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(body: V3OptionsSheet(bookIndex: 42, chapter: 8))));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1200)));
      await t.pump(const Duration(milliseconds: 300));
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('../sweep/options-sheet-${trail ? "trail" : "word"}.png'));
    });
  }
}
