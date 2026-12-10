import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/about_screen.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/bookmarks_screen.dart';
import 'package:engilify/screens/home_screen.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/screens/placeholders.dart';
import 'package:engilify/screens/plan_screen.dart';
import 'package:engilify/screens/progress_screen.dart';
import 'package:engilify/screens/search_screen.dart';

import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'bookmarks': <String>['يوحنا:3', 'المزامير:23', 'رومية:8']});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  Future<void> shot(WidgetTester t, String name, Widget screen, {int ms = 1200}) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(screen));
      await Future<void>.delayed(Duration(milliseconds: ms));
    });
    await t.pump(const Duration(milliseconds: 300));
    final err = t.takeException();
    if (err != null) debugPrint('SCREEN FAIL $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('port/$name.png'));
  }

  testWidgets('home', (t) => shot(t, '01-home', const HomeScreen()));
  testWidgets('mangalia', (t) => shot(t, '02-mangalia', const MangaliaScreen()));
  testWidgets('bible', (t) => shot(t, '03-bible', const BibleScreen()));
  testWidgets('agpeya', (t) => shot(t, '04-agpeya', const AgpeyaScreen()));
  testWidgets('module', (t) => shot(t, '05-module', ModuleScreen(module: ContentRegistry.byId('readings'))));
  testWidgets('bookmarks', (t) => shot(t, '06-bookmarks', const BookmarksScreen()));
  testWidgets('plan', (t) => shot(t, '07-plan', const PlanScreen()));
  testWidgets('progress', (t) => shot(t, '08-progress', const ProgressScreen()));
  testWidgets('search', (t) => shot(t, '09-search', const SearchScreen()));
  testWidgets('about', (t) => shot(t, '10-about', const AboutScreen()));
  testWidgets('katameros', (t) => shot(t, '11-katameros', const KatamerosScreen()));
}
