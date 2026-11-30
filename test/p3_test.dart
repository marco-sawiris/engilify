import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/commentary.dart';
import 'player_test.dart' show loadCairo, host, shoot;

Future<void> open(WidgetTester tester, Widget w) async {
  AppState.bgId.value = 'v-fire';
  await tester.pumpWidget(const SizedBox());
  await tester.runAsync(() async {
    await tester.pumpWidget(host(w));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
  });
  await tester.pump(const Duration(milliseconds: 300));
  tester.takeException();
}

Future<void> snap(WidgetTester tester, String name) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  tester.takeException();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('final/$name.png'));
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });
  testWidgets('comm', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await open(tester, const CommentaryScreen(bookIndex: 40, chapter: 1));
    await snap(tester, '80-comm-top');
    await tester.drag(find.byType(ListView), const Offset(0, -1700));
    await snap(tester, '81-comm-mid');
    await tester.drag(find.byType(ListView), const Offset(0, -99999));
    await open(tester, const CommentaryScreen(bookIndex: 40, chapter: 3));
    await tester.drag(find.byType(ListView), const Offset(0, -2200));
    await snap(tester, '82-comm-ch3');
  });
}
