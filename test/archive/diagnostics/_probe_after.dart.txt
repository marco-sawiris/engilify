import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart' show ContentRegistry;
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> boot(WidgetTester t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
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
  }

  Future<void> shoot(WidgetTester t, GlobalKey key, String name) async {
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  testWidgets('psalmody', (t) async {
    await boot(t);
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(V3ModulePage(
            module: ContentRegistry.modules.firstWhere((m) => m.id == 'psalmody')))));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 2000));
    });
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await shoot(t, key, 'after-psalmody.png');
  });

  testWidgets('agpeya read + index', (t) async {
    await boot(t);
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(const V3AgpeyaReadPage(
            entryId: 'agpeya-terce', title: 'صلاة الساعة الثالثة'))));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1800));
    });
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await shoot(t, key, 'after-agpeya-read.png');
    final f = find.text('الفهرس');
    print('index btn: ${f.evaluate().length}');
    if (f.evaluate().isNotEmpty) {
      await t.tap(f.first);
      try { await t.pumpAndSettle(const Duration(milliseconds: 60)); } catch (_) {}
      for (var i = 0; i < 16; i++) { await t.pump(const Duration(milliseconds: 90)); }
      await shoot(t, key, 'after-agpeya-index.png');
    }
  });
}
