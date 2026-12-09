import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/newui/bible_screen.dart';
import 'package:engilify/newui/home_screen.dart';
import 'package:engilify/newui/katameros_screen.dart';
import 'package:engilify/newui/khulagy_screen.dart';
import 'package:engilify/newui/mangalia_screen.dart';
import 'package:engilify/newui/search_screen.dart';

import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    for (final f in ['Amiri-Regular.ttf', 'Amiri-Bold.ttf']) {
      final d = await rootBundle.load('assets/fonts/$f');
      await (FontLoader('Amiri')..addFont(Future.value(d))).load();
    }
    await AppState.init();
  });

  testWidgets('home', (t) async {
    AppState.savePosition('المزامير', 23);
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(const HomeNxScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await t.pump(const Duration(milliseconds: 200));
    final err = t.takeException();
    if (err != null) debugPrint('EXC $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('nx/nx1-home.png'));
  });

  testWidgets('bible', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(const BibleNxScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await t.pump(const Duration(milliseconds: 200));
    final err = t.takeException();
    if (err != null) debugPrint('EXC $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('nx/nx2-bible.png'));
  });

  Future<void> shot(WidgetTester t, String name, Widget w) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await t.pump(const Duration(milliseconds: 200));
    final err = t.takeException();
    if (err != null) debugPrint('EXC $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('nx/$name.png'));
  }

  testWidgets('mangalia', (t) => shot(t, 'nx3-mangalia', const MangaliaNxScreen()));
  testWidgets('khulagy', (t) => shot(t, 'nx4-khulagy', const KhulagyNxScreen()));
  testWidgets('katameros', (t) => shot(t, 'nx5-katameros', const KatamerosNxScreen()));
  testWidgets('search', (t) => shot(t, 'nx6-search', const SearchNxScreen(initialQuery: 'المحبة')));
}
