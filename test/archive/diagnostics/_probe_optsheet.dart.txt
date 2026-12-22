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
  testWidgets('options sheet', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 4200);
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
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 2000));
    });
    for (var i = 0; i < 16; i++) { await t.pump(const Duration(milliseconds: 90)); }
    Future<void> shoot(String name) async {
      await t.runAsync(() async {
        final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 3.0);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
      });
    }
    await shoot('optsheet-top.png');
    print('SHOT optsheet-top.png');
    // نصوّر الشيت كامل: نكبّر الكانفس ونصوّر
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/optsheet-full2.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    // انزل لتحت
    final sc = find.byType(SingleChildScrollView);
    print('scrollviews=${sc.evaluate().length}');
    for (var k = 0; k < 3; k++) {
      if (sc.evaluate().isEmpty) break;
      await t.drag(sc.first, const Offset(0, -260));
      for (var i = 0; i < 8; i++) { await t.pump(const Duration(milliseconds: 60)); }
    }
    await shoot('optsheet-bottom.png');
    print('SHOT optsheet-bottom.png');
  });
}
