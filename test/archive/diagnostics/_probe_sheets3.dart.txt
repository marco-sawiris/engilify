import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/font_sheet_v3.dart';
import 'package:engilify/newui/v3/reader_tools_v3.dart';
import 'package:engilify/newui/v3/v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> run(WidgetTester t, String name, double height,
      void Function(BuildContext) open,
      {Future<void> Function(WidgetTester)? after,
      Map<String, Object> prefs = const {}}) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues(prefs);
    t.view.physicalSize = Size(1080, height);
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
              onPressed: () => open(ctx),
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
    if (after != null) { await after(t); }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 2500));
    });
    for (var i = 0; i < 16; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  testWidgets('fontsheet', (t) async =>
      run(t, 'full-fontsheet.png', 3000, (c) => showV3FontSheet(c)));
  testWidgets('bgsheet', (t) async =>
      run(t, 'full-bgsheet.png', 4200, (c) => showV3BackgroundSheet(c)));
  testWidgets('bgsheet-pics', (t) async => run(t, 'full-bgpics.png', 5200,
      (c) => showV3BackgroundSheet(c), after: (t) async {
        await t.tap(find.text('صور').first);
        for (var i = 0; i < 20; i++) {
          await t.pump(const Duration(milliseconds: 90));
        }
      }));
  testWidgets('bgsheet-vid', (t) async => run(t, 'full-bgvid.png', 8000,
      (c) => showV3BackgroundSheet(c), after: (t) async {
        await t.tap(find.text('فيديو').first);
        for (var i = 0; i < 20; i++) {
          await t.pump(const Duration(milliseconds: 90));
        }
      }));
  testWidgets('ambientsheet', (t) async =>
      run(t, 'full-ambientsheet.png', 2600, (c) => showV3AmbientSheet(c)));
  testWidgets('ambientsheet-two', (t) async => run(
      t, 'full-ambientsheet-two.png', 2900, (c) => showV3AmbientSheet(c),
      prefs: const {'ambient': 'rain', 'ambient2': 'fire'}));
}
