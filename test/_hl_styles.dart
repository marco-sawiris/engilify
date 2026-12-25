// رندر أشكال تحديد الكلمة الحالية (٢٥/١٢) — ملف فحص بصري، مش جزء من الـCI.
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
import 'package:engilify/word_timings.dart';
import '_sweep.dart' show loadFonts, tester_view;
import 'final_test.dart' show host;

Future<void> shoot(WidgetTester t, String name, Widget page) async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
  tester_view(t);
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
    SharedPreferences.setMockInitialValues(
        {'bg_v3': 'c-white', 'bible_voice': 'د.عادل نصحي'});
    await AppState.init();
    AppState.setDisplayMode(0);
    await Bible.load();
  });
  await t.pumpWidget(host(page));
  await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2600)));
  await t.pump(const Duration(milliseconds: 300));
  t.takeException();
  FlutterError.onError = prev;
  await expectLater(
      find.byType(MaterialApp), matchesGoldenFile('../sweep/$name.png'));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 2));
}

void main() {
  final names = ['hl-glow', 'hl-rect', 'hl-outline'];
  for (var i = 0; i < names.length; i++) {
    testWidgets(names[i], (t) async {
      final raw = jsonDecode(
          File('/home/sandbox/wt/nosshy-jhn8.json').readAsStringSync());
      V3ReaderPage.debugTimings = WordTimings.fromJson(raw);
      V3ReaderPage.debugPlayMs = 16700;
      kDebugHighlightStyle = i;
      await shoot(t, names[i], const V3ReaderPage(bookIndex: 42, chapter: 8));
      kDebugHighlightStyle = 0;
      V3ReaderPage.debugTimings = null;
      V3ReaderPage.debugPlayMs = null;
    });
  }
}
