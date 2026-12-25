// فحص الحواف: كل شاشة بمساحة شريط حالة (٢٤dp) وشريط تنقل (٤٨dp) — ٢٥/١٢.
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/liturgy_v3.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
import 'package:engilify/word_timings.dart';
import '_sweep.dart' show loadFonts;
import 'final_test.dart' show host;

Future<void> shoot(WidgetTester t, String name, Widget page,
    Map<String, Object> prefs) async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
  t.view.physicalSize = const Size(1080, 2340);
  t.view.devicePixelRatio = 3.0;
  // شريط حالة ٢٤dp فوق + شريط تنقل ٤٨dp تحت (زي جهاز أندرويد عادي).
  t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
  t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
  addTearDown(t.view.reset);
  final prev = FlutterError.onError;
  FlutterError.onError = (d) {
    final s = d.exceptionAsString().split('\n').first;
    if (s.contains('MissingPluginException') ||
        s.contains('Timer is still pending')) return;
    // ignore: avoid_print
    print('WIDGET-ERROR[$name]: $s');
  };
  await t.runAsync(() async {
    await loadFonts();
    SharedPreferences.setMockInitialValues(prefs);
    await AppState.init();
    AppState.setDisplayMode(0);
    await Bible.load();
  });
  await t.pumpWidget(host(page));
  await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2400)));
  await t.pump(const Duration(milliseconds: 300));
  t.takeException();
  FlutterError.onError = prev;
  await expectLater(
      find.byType(MaterialApp), matchesGoldenFile('../sweep/$name.png'));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 2));
}

void main() {
  final raw = jsonDecode(File('/home/sandbox/wt/nosshy-jhn8.json').readAsStringSync());
  final screens = <String, Widget>{
    'home': const V3HomePage(),
    'books': const V3BooksPage(),
    'reader': const V3ReaderPage(bookIndex: 42, chapter: 8),
    'agpeya': const V3AgpeyaPage(),
    'agpeya-read': const V3AgpeyaReadPage(entryId: 'agpeya-terce', title: 'صلاة الساعة الثالثة'),
    'more': const V3MorePage(),
    'splash': const V3Splash(),
    'sheet': const V3OptionsSheet(bookIndex: 42, chapter: 8),
  };
  for (final theme in ['light', 'dark']) {
    for (final e in screens.entries) {
      testWidgets('edge-${e.key}-$theme', (t) async {
        V3ReaderPage.debugTimings = WordTimings.fromJson(raw);
        V3ReaderPage.debugPlayMs = 16700;
        final prefs = <String, Object>{
          'bible_voice': 'د.عادل نصحي',
          'lastBook': 'يوحنا',
          'lastChapter': 8,
          if (theme == 'light') 'bg_v3': 'c-white',
        };
        await shoot(t, 'edge-${e.key}-$theme', e.value, prefs);
        V3ReaderPage.debugTimings = null;
        V3ReaderPage.debugPlayMs = null;
      });
    }
  }
}
