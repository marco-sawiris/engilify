import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  testWidgets('autoadvance live', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const ChannelName().ch, (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
    t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) { print('WIDGET-ERROR: ${d.exception}'); };
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });
    await t.pumpWidget(host(const V3AgpeyaReadPage(
        entryId: 'agpeya-terce', title: 'صلاة الساعة الثالثة')));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    final p = AgpeyaPlayer.instance;
    print('before: url=${p.url.value} entry=${p.entryId.value}');
    // نحاكي إن الساعة بتتشغّل: نفس الرابط + نفس الـentry + playing
    p.url.value = 'https://engilify-agpeya.pages.dev/barsoum/02.opus';
    p.entryId.value = 'agpeya-terce';
    p.duration.value = const Duration(minutes: 60);
    p.position.value = const Duration(seconds: 10);
    p.playing.value = true;
    await t.pump(const Duration(milliseconds: 100));
    final seen0 = <String>[];
    for (final e in find.byType(Text).evaluate()) {
      final d = e.widget as Text;
      final s = d.data ?? '';
      if (s.contains('المزمور') || s.contains('/')) seen0.add(s);
    }
    print('before jump texts: $seen0');
    // نقفز لمنتصف المزمور التاني (185940 + 30s)
    p.position.value = const Duration(milliseconds: 185940 + 30000);
    await t.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    final seen = <String>[];
    for (final e in find.byType(Text).evaluate()) {
      final d = e.widget as Text;
      final s = d.data ?? '';
      if (s.contains('المزمور') || s.contains('/')) seen.add(s);
    }
    print('after jump texts: $seen');
    print('paused: playing=${p.playing.value}');
    p.position.value = const Duration(seconds: 1);
    await t.pump(const Duration(milliseconds: 100));
  });
}

class ChannelName {
  const ChannelName();
  MethodChannel get ch => const MethodChannel('xyz.luan/audioplayers');
}
