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
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/widgets.dart' show GlassSheet;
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
  testWidgets('home-fix', (t) async { AppState.lastBook='لوقا'; AppState.lastChapter=1; await shoot(t, const BibleScreen(), 'home-fix', after: () async { await t.runAsync(() async { await Future<void>.delayed(const Duration(seconds: 3)); }); await t.pump(const Duration(milliseconds: 500)); }); });
  testWidgets('opts-light', (t) async {
    AppState.bgId.value = 'c-white';
    await shoot(t, const ReaderScreen(bookIndex: 41, chapter: 4), 'opts-light', after: () async {
      await t.tap(find.byIcon(Icons.tune_rounded).first);
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 900));
      await t.tap(find.text('الخط'), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 900));
    });
  });
  for (final tb in [('0', Icons.chrome_reader_mode_outlined), ('2', Icons.wallpaper_outlined), ('3', Icons.spa_outlined)]) {
    testWidgets('opts-light-${tb.$1}', (t) async {
      AppState.bgId.value = 'c-white';
      await shoot(t, const ReaderScreen(bookIndex: 41, chapter: 4), 'opts-light-${tb.$1}', after: () async {
        await t.tap(find.byIcon(Icons.tune_rounded).first);
        await t.pump(const Duration(milliseconds: 900));
        final f = find.descendant(of: find.byType(GlassSheet), matching: find.byIcon(tb.$2)); print("C ${f.evaluate().length} ${t.getCenter(f.first)}"); await t.tapAt(t.getCenter(f.first)); await t.pump(const Duration(milliseconds: 300)); print("EXC ${t.takeException()}");
        await t.pump(const Duration(milliseconds: 1500));
        await t.runAsync(() async { await Future<void>.delayed(const Duration(seconds: 1)); });
        await t.pump(const Duration(milliseconds: 500));
      });
    });
  }
  testWidgets('mark-sync', (t) async {
    await AppState.prefs.setBool('player_collapsed', false);
    AppState.bgId.value = 'v-fire';
    final tr = tracks.firstWhere((x) => x.subtitle.contains('الدرامي') && x.bookIndex == 40 && x.chapter == 4);
    await shoot(t, ReaderScreen(bookIndex: 40, chapter: 4, track: tr, previewVerse: 4, previewGroup: 0), 'mark-sync');
  });
  testWidgets('pill', (t) async {
    await AppState.prefs.setBool('player_collapsed', true);
    AppState.bgId.value = 'v-fire';
    final tr = tracks.firstWhere((x) => x.subtitle.contains('الدرامي') && x.bookIndex == 43 && x.chapter == 1);
    await shoot(t, ReaderScreen(bookIndex: 43, chapter: 1, track: tr, previewVerse: 1, previewGroup: 0), 'pill');
  });
  testWidgets('pill-full', (t) async {
    await AppState.prefs.setBool('player_collapsed', false);
    AppState.bgId.value = 'v-fire';
    final tr = tracks.firstWhere((x) => x.subtitle.contains('الدرامي') && x.bookIndex == 43 && x.chapter == 1);
    await shoot(t, ReaderScreen(bookIndex: 43, chapter: 1, track: tr, previewVerse: 1, previewGroup: 0), 'pill-full');
  });
  testWidgets('opts-dark', (t) async {
    AppState.bgId.value = 'v-fire';
    AppState.setFontFamily('almarai');
    await shoot(t, const ReaderScreen(bookIndex: 41, chapter: 1), 'opts-dark', after: () async {
      await t.tap(find.byIcon(Icons.tune_rounded).first);
      await t.pump(const Duration(milliseconds: 900));
      await t.tap(find.text('الخط'), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 900));
    });
    AppState.setFontFamily('cairo');
  });
  testWidgets('bible', (t) async => shoot(t, const BibleScreen(), 'bible-screen', after: () async { await t.runAsync(() async { await Future<void>.delayed(const Duration(seconds: 3)); }); await t.pump(const Duration(milliseconds: 500)); }));
  for (final id in ['agpeya-sext','agpeya-terce','agpeya-none','agpeya-vespers','agpeya-compline','agpeya-veil','agpeya-night1','agpeya-night2','agpeya-night3']) {
    testWidgets('bn-$id', (t) async => shoot(t, EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == id)), 'bn-$id'));
  }
  testWidgets('synaxarium', (t) async => shoot(t, SynaxariumScreen(date: DateTime(2026, 12, 3)), 'coptic-synaxarium', after: () async {
    await t.tap(find.byIcon(Icons.expand_more).first);
  }));
}
