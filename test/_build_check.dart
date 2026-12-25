// فحص شاشات نسخة ٠.١.٨٩+١٠٦: الأجبية بقارئ جرجس (فيه «الستار») + شاشة القراية.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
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
    AgpeyaPlayer.instance.readerName = 'جرجس فلتاؤس';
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
  final prefs = {'bg_v3': 'c-white', 'bible_voice': 'د.عادل نصحي', 'sync_style': 1};
  testWidgets('agpeya-gerges', (t) async {
    await shoot(t, 'agpeya-gerges', const V3AgpeyaPage(), prefs);
  });
  testWidgets('veil-read', (t) async {
    await shoot(t, 'veil-read',
        const V3AgpeyaReadPage(entryId: 'agpeya-veil', title: 'صلاة الستار'), prefs);
  });
}
