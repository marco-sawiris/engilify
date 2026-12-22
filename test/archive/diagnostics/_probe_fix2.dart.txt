import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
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

  testWidgets('reader long', (t) async {
    await boot(t);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) { print('WIDGET-ERROR: ${d.exception}'); };
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key, child: host(const V3ReaderPage(bookIndex: 0, chapter: 1))));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 3500));
    });
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await shoot(t, key, 'fix-reader.png');
  });

  testWidgets('sheet phone', (t) async {
    await boot(t);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) { print('WIDGET-ERROR: ${d.exception}'); };
    final key = GlobalKey();
    final btn = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(Builder(builder: (ctx) {
        return Scaffold(
          backgroundColor: const Color(0xFF05070C),
          body: Center(
            child: ElevatedButton(
                key: btn,
                onPressed: () => showV3OptionsSheet(ctx, bookIndex: 39, chapter: 1),
                child: const Text('open')),
          ),
        );
      })),
    ));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.byKey(btn));
    try { await t.pumpAndSettle(const Duration(milliseconds: 80)); } catch (_) {}
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1800));
    });
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await shoot(t, key, 'fix-sheet-top.png');
    // انزل لآخر الشيت
    final sc = find.byType(SingleChildScrollView);
    for (var k = 0; k < 4; k++) {
      if (sc.evaluate().isEmpty) break;
      await t.drag(sc.first, const Offset(0, -300));
      for (var i = 0; i < 8; i++) { await t.pump(const Duration(milliseconds: 60)); }
    }
    await t.pump(const Duration(milliseconds: 300));
    await shoot(t, key, 'fix-sheet-bottom.png');
  });
}
