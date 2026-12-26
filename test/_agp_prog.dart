import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('agpeya progress reacts', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    FlutterError.onError = (d) => print('WIDGET-ERROR: ${d.exception}');

    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });
    await t.pumpWidget(host(const V3AgpeyaReadPage(entryId: 'agpeya-prime', title: 'باكر')));
    for (var i = 0; i < 15; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1200)));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }

    double? readValue() {
      for (final e in find.byType(LinearProgressIndicator).evaluate()) {
        final w = e.widget as LinearProgressIndicator;
        return w.value;
      }
      return null;
    }

    print('BEFORE ${readValue()}');
    final p = AgpeyaPlayer.instance;
    print('entryId=${p.entryId.value} url=${p.url.value}');
    p.entryId.value = 'agpeya-prime';
    p.url.value = 'https://example.com/x.m4a';
    p.duration.value = const Duration(minutes: 4);
    p.position.value = const Duration(seconds: 60);
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
    print('AFTER60 ${readValue()}');
    p.position.value = const Duration(seconds: 120);
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
    print('AFTER120 ${readValue()}');
    var times = <String>[];
    for (final e in find.byType(Text).evaluate()) {
      final w = e.widget as Text;
      final s = w.data ?? w.textSpan?.toPlainText() ?? '';
      if (s.contains('/') || s.contains(':')) times.add(s);
    }
    print('TIMES ${times.take(6).toList()}');
  });
}
