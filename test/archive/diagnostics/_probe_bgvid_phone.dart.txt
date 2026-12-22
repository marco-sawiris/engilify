import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/reader_tools_v3.dart';
import 'package:engilify/newui/v3/v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> shoot(WidgetTester t, GlobalKey key, String name) async {
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  testWidgets('video tab on a phone', (t) async {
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
    final key = GlobalKey();
    final btn = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(Builder(builder: (ctx) {
        return Scaffold(
          backgroundColor: V3.ground,
          body: Center(
            child: ElevatedButton(
              key: btn,
              onPressed: () => showV3BackgroundSheet(ctx),
              child: const Text('open'),
            ),
          ),
        );
      })),
    ));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.byKey(btn));
    try { await t.pumpAndSettle(const Duration(milliseconds: 80)); } catch (_) {}
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.tap(find.text('فيديو').first);
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 2200));
    });
    for (var i = 0; i < 16; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await shoot(t, key, 'bgvid-phone-1.png');
    for (var k = 0; k < 3; k++) {
      await t.drag(find.byType(SingleChildScrollView).last,
          const Offset(0, -420), warnIfMissed: false);
      for (var i = 0; i < 12; i++) { await t.pump(const Duration(milliseconds: 60)); }
    }
    await shoot(t, key, 'bgvid-phone-2.png');
    for (var k = 0; k < 6; k++) {
      await t.drag(find.byType(SingleChildScrollView).last,
          const Offset(0, -420), warnIfMissed: false);
      for (var i = 0; i < 12; i++) { await t.pump(const Duration(milliseconds: 60)); }
    }
    await shoot(t, key, 'bgvid-phone-3.png');
  });
}
