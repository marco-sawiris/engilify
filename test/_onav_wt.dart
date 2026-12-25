// العربية الجديدة بتوقيتات كلماتها (onav-*): رندر القراية بالتلوين (٢٥/١٢).
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/word_timings.dart';
import '_sweep.dart' show loadFonts, tester_view;
import 'final_test.dart' show host;

Future<void> shoot(WidgetTester t, String name, Widget page,
    Map<String, Object> prefs) async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
  tester_view(t);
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
  final raw = jsonDecode(File('/tmp/omrk1.json').readAsStringSync());
  for (final theme in ['light', 'dark']) {
    testWidgets('onav-wt-$theme', (t) async {
      V3ReaderPage.debugTimings = WordTimings.fromJson(raw);
      // 42820ms = «وَأَهْلُ» في مرقس ١:٥ من ملف العربية الجديدة.
      V3ReaderPage.debugPlayMs = 42820;
      await shoot(
          t,
          'onav-wt-$theme',
          const V3ReaderPage(bookIndex: 40, chapter: 1),
          theme == 'light'
              ? {'bg_v3': 'c-white', 'bible_voice': 'العربية الجديدة', 'sync_style': 1}
              : {'bible_voice': 'العربية الجديدة', 'sync_style': 1});
      V3ReaderPage.debugTimings = null;
      V3ReaderPage.debugPlayMs = null;
    });
  }
}
