// شكل التحديد من إعدادات المستخدم: مستطيل بكيرف ٦ و١٠ + الأجبية + الشيت (٢٥/١٢).
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
import 'package:engilify/word_timings.dart';
import '_sweep.dart' show loadFonts, tester_view;
import 'final_test.dart' show host;

Future<void> shoot(WidgetTester t, String name, Widget page,
    Map<String, Object> prefs, {Size size = const Size(1080, 2340), double dpr = 3.0}) async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
  if (size == const Size(1080, 2340)) {
    tester_view(t);
  } else {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = dpr;
    addTearDown(t.view.reset);
  }
  final prev = FlutterError.onError;
  FlutterError.onError = (d) {
    final s = d.exceptionAsString().split('\n').first;
    if (s.contains('MissingPluginException') || s.contains('Timer is still pending')) return;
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
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2600)));
  await t.pump(const Duration(milliseconds: 300));
  t.takeException();
  FlutterError.onError = prev;
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('../sweep/$name.png'));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 2));
}

void main() {
  final raw = jsonDecode(File('/home/sandbox/wt/nosshy-jhn8.json').readAsStringSync());
  final prefs = {'bg_v3': 'c-white', 'bible_voice': 'د.عادل نصحي', 'sync_style': 1};
  // كلمة فيها تشكيل وبتنزل تحت السطر: «أَمْسَكَتْ» (أول كلمة في الآية ٣)
  // و«في» (الكلمة السابعة).
  for (final w in [
    (16000, 'amskat'),
    (14000, 'fariseen'),
    (16700, 'fi')
  ]) {
    testWidgets('box-${w.$2}', (t) async {
      V3ReaderPage.debugTimings = WordTimings.fromJson(raw);
      V3ReaderPage.debugPlayMs = w.$1;
      await shoot(t, 'box-${w.$2}',
          const V3ReaderPage(bookIndex: 42, chapter: 8), prefs);
      V3ReaderPage.debugTimings = null;
      V3ReaderPage.debugPlayMs = null;
    });
  }
  for (final r in [6.0, 10.0]) {
    testWidgets('sync-rect-r${r.toInt()}', (t) async {
      V3ReaderPage.debugTimings = WordTimings.fromJson(raw);
      V3ReaderPage.debugPlayMs = 16700;
      kWordBoxRadius = r;
      await shoot(t, 'sync-rect-r${r.toInt()}',
          const V3ReaderPage(bookIndex: 42, chapter: 8), prefs);
      kWordBoxRadius = 6;
      V3ReaderPage.debugTimings = null;
      V3ReaderPage.debugPlayMs = null;
    });
  }
  testWidgets('agpeya-rect', (t) async {
    V3AgpeyaReadPage.debugSectionProgress = 0.55;
    await shoot(t, 'agpeya-rect',
        const V3AgpeyaReadPage(entryId: 'agpeya-terce', title: 'صلاة الساعة الثالثة'), prefs);
    V3AgpeyaReadPage.debugSectionProgress = null;
  });
  testWidgets('sheet-styles', (t) async {
    await shoot(t, 'sheet-styles',
        const V3OptionsSheet(bookIndex: 42, chapter: 8),
        {'bg_v3': 'c-white'},
        size: const Size(1200, 3400), dpr: 2.0);
  });
}
