import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import '_sweep.dart' show loadFonts, tester_view;
import 'final_test.dart' show host;

Future<void> shot(WidgetTester t, String name, Widget page, void Function() prep,
    {bool tapSave = false}) async {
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
    SharedPreferences.setMockInitialValues({'bg_v3': 'c-white'});
    await AppState.init();
    await Bible.load();
    prep();
  });
  await t.pumpWidget(host(page));
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2600)));
  await t.pump(const Duration(milliseconds: 300));
  if (tapSave) {
    await t.tap(find.text('حفظ').first);
    await t.pump(const Duration(milliseconds: 400));
  }
  t.takeException();
  FlutterError.onError = prev;
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('../sweep/$name.png'));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 2));
}

void main() {
  testWidgets('bm-home-saved', (t) async {
    await shot(t, 'bm-home-saved', const V3HomePage(), () {}, tapSave: true);
  });
  testWidgets('bm-list', (t) async {
    await shot(t, 'bm-list', const V3BookmarksPage(), () {
      AppState.toggleBookmark('مرقس 1');
      AppState.toggleBookmark('مزامير 23');
      AppState.toggleBookmark('يوحنا 3');
    });
  });
}
