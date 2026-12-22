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
import 'package:engilify/widgets.dart' show BgBackdrop;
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
      AppState.setBg('g-soft');
    });
  }

  Future<void> shot(WidgetTester t, GlobalKey key, String name) async {
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  testWidgets('bg-only', (t) async {
    await boot(t);
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(BgBackdrop(bg: AppState.bgById('g-soft'), child: const SizedBox.expand())),
    ));
    for (var i = 0; i < 10; i++) { await t.pump(const Duration(milliseconds: 80)); }
    await shot(t, key, 'grad-bg.png');
  });

  testWidgets('reader', (t) async {
    await boot(t);
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(const V3ReaderPage(bookIndex: 0, chapter: 1)),
    ));
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await shot(t, key, 'grad-reader.png');
  });
}
