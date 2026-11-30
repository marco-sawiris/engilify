import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/highlights.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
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
  testWidgets('menus', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final r = ReaderScreen(bookIndex: 40, chapter: 1);
    await open(tester, r);
    Highlights.set([Highlights.key(40, 1, 3)], 'cyan');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.apps_rounded));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('final/76-morph.png'));
    await snap(tester, '70-tools');
    Navigator.of(tester.element(find.byType(Scaffold).first)).pop();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.longPress(find.textContaining('صَوْتُ').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.textContaining('كَمَا').first);
    await snap(tester, '71-selection');
    await tester.tap(find.byIcon(Icons.palette_outlined));
    await snap(tester, '72-color');
    Highlights.set([Highlights.key(40, 1, 4), Highlights.key(40, 1, 5)], 'violet');
    Highlights.set([Highlights.key(40, 1, 1)], 'blue');
    Highlights.set([Highlights.key(40, 1, 8)], 'indigo');
    await open(tester, const HighlightsScreen());
    await snap(tester, '73-highlights');
    Highlights.map.value = {};
    await open(tester, const HighlightsScreen());
    await snap(tester, '75-empty');
    await open(tester, EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((e) => e.id == 'agpeya-vespers')));
    await snap(tester, '74-vespers');
  });
}
