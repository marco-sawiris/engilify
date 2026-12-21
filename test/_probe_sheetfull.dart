import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
import 'package:engilify/newui/v3/v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  testWidgets('options sheet full', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    // شاشة طويلة عشان الشيت كله يبان في صورة واحدة
    t.view.physicalSize = const Size(1080, 4400);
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
              onPressed: () => showV3OptionsSheet(ctx, bookIndex: 39, chapter: 1),
              child: const Text('open'),
            ),
          ),
        );
      })),
    ));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.byKey(btn));
    try { await t.pumpAndSettle(const Duration(milliseconds: 80)); } catch (_) {}
    for (var i = 0; i < 24; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 2000));
    });
    for (var i = 0; i < 16; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/sheetfull.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT sheetfull.png');
  });
}
