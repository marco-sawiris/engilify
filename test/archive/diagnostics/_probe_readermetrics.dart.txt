import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  testWidgets('reader metrics', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
    t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
    addTearDown(t.view.reset);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });
    await t.pumpWidget(host(const V3ReaderPage(bookIndex: 42, chapter: 3, startVerse: 16)));
    await t.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds: 2000)); });
    for (var i = 0; i < 14; i++) { await t.pump(const Duration(milliseconds: 90)); }
    for (final e in find.byType(Scrollable).evaluate()) {
      final st = (e as StatefulElement).state as ScrollableState;
      final p = st.position;
      // ignore: avoid_print
      print('SCROLL viewport=${p.viewportDimension.toStringAsFixed(1)} max=${p.maxScrollExtent.toStringAsFixed(1)} px=${p.pixels.toStringAsFixed(1)}');
    }
  });
}
