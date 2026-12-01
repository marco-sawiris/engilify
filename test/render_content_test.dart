import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/commentary.dart';
import 'package:engilify/screens/daily_readings_screen.dart';
import 'player_test.dart' show loadCairo, host;

/// Local reference renders for the newly imported screens. Not committed.
void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  Future<void> shoot(WidgetTester tester, Widget screen, String name) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(screen));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('matthew commentary', (tester) async {
    await shoot(tester, const CommentaryScreen(bookIndex: 39, chapter: 1), 'matthew-1-commentary');
  });

  testWidgets('genesis commentary (two authors)', (tester) async {
    await shoot(tester, const CommentaryScreen(bookIndex: 0, chapter: 1), 'genesis-1-commentary');
  });

  testWidgets('daily readings', (tester) async {
    await shoot(tester, DailyReadingsScreen(date: DateTime(2026, 12, 2)), 'daily-readings-2026-12-02');
  });
}
