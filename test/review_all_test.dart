// مراجعة شاملة: ريندر لكل شاشات التطبيق (اختبار فقط، لا يغيّر كود التطبيق).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/widgets.dart' show kGlassRowsDemo, kReaderBottomFade;
import 'package:engilify/bible.dart';
import 'package:engilify/screens/coptic_screens.dart';
import 'package:engilify/screens/splash_screen.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/screens/home_dir_d.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/about_screen.dart';
import 'package:engilify/screens/library_screen.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/plan_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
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
  Future<void> shoot(WidgetTester t, Widget w, String name, {Future<void> Function()? after, Size size = const Size(1080, 2400), bool precacheBg = false}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await t.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await t.pump(const Duration(milliseconds: 300));
    if (precacheBg) {
      // صور الخلفيات بتتحمل لا مركزيًا: لازم نستناها تتفك قبل تصوير اللوحة.
      await t.runAsync(() async {
        final ctx = t.element(find.byType(MaterialApp));
        for (final b in AppState.backgrounds) {
          if (b.asset == null) continue;
          try { await precacheImage(AssetImage(b.asset!), ctx); } catch (_) {}
        }
      });
      await t.pump(const Duration(milliseconds: 300));
    }
    if (after != null) { await after(); await t.pump(const Duration(milliseconds: 300)); }
    t.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('rv-home', (t) async => shoot(t, const HomeDirD(), 'rv-home'));
  testWidgets('rv-bible', (t) async => shoot(t, const BibleScreen(), 'rv-bible', after: () async {
    await t.runAsync(() async { await Future<void>.delayed(const Duration(seconds: 3)); });
    await t.pump(const Duration(milliseconds: 500));
  }));
  testWidgets('rv-mangalia', (t) async => shoot(t, const MangaliaScreen(), 'rv-mangalia'));
  testWidgets('rv-daily', (t) async => shoot(t, const DailyReadingsScreen(), 'rv-daily'));
  testWidgets('rv-plan', (t) async => shoot(t, const PlanScreen(), 'rv-plan'));
  testWidgets('rv-agpeya', (t) async => shoot(t, const AgpeyaScreen(), 'rv-agpeya'));
  testWidgets('rv-calendar', (t) async => shoot(t, CopticCalendarScreen(today: DateTime(2026, 12, 3)), 'rv-calendar'));
  testWidgets('rv-synax', (t) async => shoot(t, SynaxariumScreen(date: DateTime(2026, 12, 3)), 'rv-synax'));
  testWidgets('rv-reader', (t) async => shoot(t, const ReaderScreen(bookIndex: 41, chapter: 1), 'rv-reader', after: () async {
    await t.runAsync(() async { await Future<void>.delayed(const Duration(seconds: 2)); });
    await t.pump(const Duration(milliseconds: 500));
  }));
  testWidgets('rv-reader-options', (t) async => shoot(t, const ReaderScreen(bookIndex: 41, chapter: 1), 'rv-reader-options', precacheBg: true, after: () async {
    AppState.bgId.value = AppState.backgrounds.firstWhere((b) => b.label.contains('أبيض')).id;
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds: 400)); });
    await t.tap(find.text('خيارات القراءة').last);
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('الخلفية').last);
    await t.pump(const Duration(milliseconds: 500));
  }));
  testWidgets('rv-bg-grid', (t) async => shoot(t, const ReaderScreen(bookIndex: 41, chapter: 1), 'rv-bg-grid', precacheBg: true, after: () async {
    await t.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds: 400)); });
    await t.tap(find.text('خيارات القراءة').last);
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('الخلفية').last);
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('صور').last);
    await t.pump(const Duration(milliseconds: 600));
  }));
  testWidgets('rv-bg-video', (t) async => shoot(t, const ReaderScreen(bookIndex: 41, chapter: 1), 'rv-bg-video', precacheBg: true, after: () async {
    await t.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds: 400)); });
    await t.tap(find.text('خيارات القراءة').last);
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('الخلفية').last);
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('المشاهد المرئية').last);
    await t.pump(const Duration(milliseconds: 600));
    AppState.setBg('rv-clouds');
    await t.pump(const Duration(milliseconds: 600));
  }));
  testWidgets('rv-mangalia-glass', (t) async {
    kGlassRowsDemo = true;
    await shoot(t, const MangaliaScreen(), 'rv-mangalia-glass');
    kGlassRowsDemo = false;
  });
  testWidgets('rv-plan-glass', (t) async {
    kGlassRowsDemo = true;
    await shoot(t, const PlanScreen(), 'rv-plan-glass');
    kGlassRowsDemo = false;
  });
  testWidgets('rv-reader-fade', (t) async {
    kReaderBottomFade = true;
    await shoot(t, const ReaderScreen(bookIndex: 41, chapter: 1), 'rv-reader-fade', after: () async {
      await t.runAsync(() async { await Future<void>.delayed(const Duration(seconds: 2)); });
      await t.pump(const Duration(milliseconds: 500));
    });
    kReaderBottomFade = false;
  });
  testWidgets('rv-reader-bottom', (t) async => shoot(t, const ReaderScreen(bookIndex: 41, chapter: 1), 'rv-reader-bottom', after: () async {
    AppState.setFontScale(1.8);
    await t.pump(const Duration(milliseconds: 400));
    await t.runAsync(() async { await Future<void>.delayed(const Duration(seconds: 2)); });
    for (var i = 0; i < 14; i++) {
      await t.drag(find.byType(ListView).first, const Offset(0, -700));
      await t.pump(const Duration(milliseconds: 120));
    }
    await t.pump(const Duration(milliseconds: 600));
    AppState.setFontScale(1.0);
  }));
  testWidgets('rv-splash', (t) async => shoot(t, const SplashScreen(progress: 0.87), 'rv-splash'));
  testWidgets('rv-library', (t) async => shoot(t, const LibraryScreen(), 'rv-library'));
  testWidgets('rv-library-stats', (t) async => shoot(t, const LibraryScreen(initialTab: 1), 'rv-library-stats'));
  testWidgets('rv-library-recent', (t) async => shoot(t, const LibraryScreen(initialTab: 2), 'rv-library-recent'));
  testWidgets('rv-about', (t) async => shoot(t, const AboutScreen(), 'rv-about'));
  testWidgets('rv-hour', (t) async => shoot(t, ModuleScreen(module: ContentRegistry.byId('agpeya')), 'rv-hour', after: () async {
    await t.runAsync(() async { await Future<void>.delayed(const Duration(seconds: 2)); });
    await t.pump(const Duration(milliseconds: 500));
  }));
  for (final id in ['agpeya-prime','agpeya-terce','agpeya-sext','agpeya-none','agpeya-vespers','agpeya-compline','agpeya-veil','agpeya-night1','agpeya-night2','agpeya-night3']) {
    testWidgets('rv-$id', (t) async => shoot(t, EntryScreen(entry: ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == id)), 'rv-$id'));
  }
}
