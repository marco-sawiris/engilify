import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/coptic_screens.dart';
import 'package:engilify/screens/splash_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/daily_readings_screen.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'player_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    AppState.setPartNav('chips');
    await Bible.load();
  });
  Future<void> shoot(WidgetTester t, Widget w, String name, {Future<void> Function()? after, Size size = const Size(1080, 2400)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await t.pump(const Duration(milliseconds: 300));
    if (after != null) { await after(); await t.pump(const Duration(milliseconds: 300)); }
    t.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }
  testWidgets('calendar', (t) async => shoot(t, CopticCalendarScreen(today: DateTime(2026, 12, 3)), 'coptic-calendar'));
  testWidgets('syn-list', (t) async => shoot(t, SynaxariumScreen(date: DateTime(2026, 12, 3)), 'coptic-synaxarium-list'));
  testWidgets('syn-list2', (t) async => shoot(t, SynaxariumScreen(date: DateTime(2026, 10, 10)), 'coptic-synaxarium-list2'));
  testWidgets('daily', (t) async => shoot(t, const DailyReadingsScreen(), 'daily-readings-now'));
  testWidgets('splash', (t) async => shoot(t, const SplashScreen(progress: 0.87), 'splash-new'));
  testWidgets('splash-full', (t) async => shoot(t, const SplashScreen(progress: 0.87), 'splash-1080x2340', size: const Size(1080, 2340)));
  testWidgets('hour6', (t) async => shoot(t, EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == 'agpeya-sext')), 'hour-sixth-flat'));
  testWidgets('hour1', (t) async => shoot(t, EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.title == 'صلاة باكر')), 'hour-prime-flat'));
  for (final id in ['agpeya-vespers','agpeya-compline','agpeya-veil','agpeya-night1','agpeya-night2','agpeya-night3','agpeya-terce','agpeya-none']) {
    testWidgets('hx-$id', (t) async => shoot(t, EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == id)), 'hx-$id'));
  }
  for (final o in [('v9', 0.56, 0.0), ('new', 0.82, -1.0), ('square', 1.0, -1.0)]) {
    testWidgets('ratio-${o.$1}', (t) async {
      debugHeaderRatio = o.$2; debugHeaderAnchor = o.$3;
      await shoot(t, EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == 'agpeya-prime')), 'ratio-${o.$1}');
      debugHeaderRatio = null; debugHeaderAnchor = null;
    });
  }
  testWidgets('prime-banner', (t) async => shoot(t, EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == 'agpeya-prime')), 'prime-banner'));
  testWidgets('bible', (t) async => shoot(t, const BibleScreen(), 'bible-screen', after: () async { await t.runAsync(() async { await Future<void>.delayed(const Duration(seconds: 3)); }); await t.pump(const Duration(milliseconds: 500)); }));
  for (final id in ['agpeya-sext','agpeya-terce','agpeya-none','agpeya-vespers','agpeya-compline','agpeya-veil','agpeya-night1','agpeya-night2','agpeya-night3']) {
    testWidgets('bn-$id', (t) async => shoot(t, EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == id)), 'bn-$id'));
  }
  testWidgets('synaxarium', (t) async => shoot(t, SynaxariumScreen(date: DateTime(2026, 12, 3)), 'coptic-synaxarium', after: () async {
    await t.tap(find.byIcon(Icons.expand_more).first);
  }));
}
