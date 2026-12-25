// الرئيسية من غير الشريط اللوني تحت (٢٥/١٢) — فاتح وغامق.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import '_sweep.dart' show loadFonts;
import 'final_test.dart' show host;

Future<void> shoot(WidgetTester t, String name, Map<String, Object> prefs) async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
  t.view.physicalSize = const Size(1080, 2340);
  t.view.devicePixelRatio = 3.0;
  t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
  t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
  addTearDown(t.view.reset);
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
  await t.pumpWidget(host(const V3HomePage()));
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2400)));
  await t.pump(const Duration(milliseconds: 300));
  t.takeException();
  FlutterError.onError = prev;
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('../sweep/$name.png'));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 2));
}

void main() {
  for (final theme in ['light', 'dark']) {
    testWidgets('home-edge-$theme', (t) async {
      await shoot(t, 'home-edge-$theme', {
        'lastBook': 'يوحنا',
        'lastChapter': 8,
        if (theme == 'light') 'bg_v3': 'c-white',
      });
    });
  }
}
