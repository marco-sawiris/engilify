import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/newui/about_screen.dart';
import 'package:engilify/newui/bible_screen.dart';
import 'package:engilify/newui/bookmarks_screen.dart';
import 'package:engilify/newui/plan_screen.dart';
import 'package:engilify/newui/progress_screen.dart';
import 'package:engilify/newui/settings_screen.dart';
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

  Future<void> seed() async {
    await Bible.load();
    for (final b in ['المزامير', 'يوحنا', 'متى']) {
      final i = Bible.indexOfBook(b);
      for (var c = 1; c <= 8; c++) {
        AppState.markRead(i, c);
      }
    }
    for (final r in ['المزامير:23', 'يوحنا:3', 'متى:5']) {
      if (!AppState.isBookmarked(r)) AppState.toggleBookmark(r);
    }
    Plans.build();
    final p = Plans.all.first;
    for (final d in p.days.take(6)) {
      if (!AppState.isPlanDayDone(p.id, d.day)) AppState.togglePlanDay(p.id, d.day);
    }
  }

  testWidgets('bookmarks', (t) async {
    await seed();
    await shot(t, 'nx7-bookmarks', const BookmarksNxScreen());
  });
  testWidgets('plan', (t) async {
    await seed();
    await shot(t, 'nx8-plan', const PlanNxScreen());
  });
  testWidgets('progress', (t) async {
    await seed();
    await shot(t, 'nx9-progress', const ProgressNxScreen());
  });
  testWidgets('settings', (t) => shot(t, 'nx10-settings', const SettingsNxScreen()));
  testWidgets('about', (t) => shot(t, 'nx11-about', const AboutNxScreen()));
  testWidgets('home-bg', (t) async {
    AppState.savePosition('المزامير', 23);
    await shot(t, 'nx12-home-bg', HomeNxScreen(bg: AppState.bgById('ph-night')));
  });
}
