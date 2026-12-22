import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/home_screen.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/screens/placeholders.dart';
import 'package:engilify/screens/about_screen.dart';
import 'package:engilify/screens/bookmarks_screen.dart';
import 'package:engilify/screens/plan_screen.dart';
import 'package:engilify/screens/progress_screen.dart';
import 'package:engilify/screens/search_screen.dart';

import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    for (final fam in ['Amiri', 'Almarai']) {
      for (final f in (fam == 'Amiri' ? ['Amiri-Regular.ttf', 'Amiri-Bold.ttf'] : ['Almarai-Regular.ttf', 'Almarai-Bold.ttf', 'Almarai-ExtraBold.ttf'])) {
        final d = await rootBundle.load('assets/fonts/$f');
        await (FontLoader(fam)..addFont(Future.value(d))).load();
      }
    }
    await AppState.init();
    await Bible.load();
  });

  Future<void> shoot(WidgetTester t, String name, Widget screen, {bool mid = false, String? type}) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    final p = AgpeyaPlayer.instance;
    p.url.value = null;
    p.entryId.value = '';
    p.playing.value = false;
    p.position.value = Duration.zero;
    p.duration.value = Duration.zero;
    p.localLinks.value = {};
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(screen));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await t.pump(const Duration(milliseconds: 300));
    if (mid) {
      final sv = find.byType(Scrollable);
      if (sv.evaluate().isNotEmpty) {
        final pos = t.state<ScrollableState>(sv.first).position;
        pos.jumpTo(pos.maxScrollExtent * 0.5);
        await t.pump(const Duration(milliseconds: 300));
      }
    }
    final err = t.takeException();
    if (err != null) debugPrint('EXC $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('portaudit/$name.png'));
  }

  testWidgets('home', (t) => shoot(t, 'home', const HomeScreen(), mid: true));
  testWidgets('agpeya', (t) => shoot(t, 'agpeya', const AgpeyaScreen(), mid: true));
  testWidgets('mangalia', (t) => shoot(t, 'mangalia', const MangaliaScreen(), mid: true));
  testWidgets('module', (t) {
    final sext = ContentRegistry.byId('agpeya').entries.firstWhere((e) => e.id == 'agpeya-sext');
    return shoot(t, 'module', EntryScreen(entry: sext), mid: true);
  });
  testWidgets('katameros', (t) => shoot(t, 'katameros', const KatamerosScreen()));
  testWidgets('khulagy', (t) => shoot(t, 'khulagy', const KhulagyScreen()));
  testWidgets('about', (t) => shoot(t, 'about', const AboutScreen(), mid: true));
  testWidgets('bookmarks', (t) => shoot(t, 'bookmarks', const BookmarksScreen(), mid: true));
  testWidgets('plan', (t) => shoot(t, 'plan', const PlanScreen(), mid: true));
  testWidgets('progress', (t) => shoot(t, 'progress', const ProgressScreen(), mid: true));
  testWidgets('search', (t) async {
    await shoot(t, 'search', const SearchScreen());
    await t.enterText(find.byType(TextField).first, 'المزمور');
    await t.pump(const Duration(milliseconds: 500));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('portaudit/search-typed.png'));
  });
}
