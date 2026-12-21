import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/reader_screen.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  testWidgets('reader options sheet', (t) async {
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
    await t.pumpWidget(RepaintBoundary(
        key: key, child: host(const ReaderScreen(bookIndex: 39, chapter: 1))));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }

    Future<void> shoot(String name) async {
      await t.runAsync(() async {
        final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 2.0);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
      });
      print('SHOT $name');
    }

    await shoot('ro-reader.png');
    // افتح شيت الخيارات
    final tune = find.byIcon(Icons.tune_rounded);
    print('tune count=${tune.evaluate().length}');
    if (tune.evaluate().isNotEmpty) {
      await t.tap(tune.first, warnIfMissed: false);
      for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
      await shoot('ro-tab-display.png');
      // تبويب الخط
      final fontTab = find.text('الخط');
      print('fonttab count=${fontTab.evaluate().length}');
      if (fontTab.evaluate().isNotEmpty) {
        await t.tap(fontTab.first, warnIfMissed: false);
        for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
        await shoot('ro-tab-font.png');
      }
    }
  });
}
