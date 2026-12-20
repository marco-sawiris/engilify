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
  testWidgets('bg sheet', (t) async {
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
    try {
      await t.pumpAndSettle(const Duration(milliseconds: 80));
    } catch (_) {}
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 2500));
    });
    for (var i = 0; i < 16; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    print('solids=${AppState.backgrounds.where((b) => b.video == null && b.asset == null).length} '
        'videos=${AppState.backgrounds.where((b) => b.video != null).length} '
        'pics=${AppState.backgrounds.where((b) => b.video == null && b.asset != null).length} '
        'total=${AppState.backgrounds.length}');
    Future<void> shoot(String name) async {
      await t.runAsync(() async {
        final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 3.0);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
      });
    }

    await shoot('bgsheet.png');

    // انزل لآخر الشيت: آخر صف (التغميق + العدد) لازم يبان كامل فوق شريط النظام.
    try {
      await t.pumpAndSettle(const Duration(milliseconds: 80));
    } catch (_) {}
    await t.ensureVisible(find.text('تغميق الخلفية'));
    await t.pump(const Duration(milliseconds: 200));
    await t.ensureVisible(find.text('كحلي'));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    try {
      await t.pumpAndSettle(const Duration(milliseconds: 80));
    } catch (_) {}
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await shoot('bgsheet-bottom.png');

    await t.ensureVisible(find.text('صور'));
    await t.pump(const Duration(milliseconds: 200));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await shoot('bgsheet-pics.png');

    for (final lbl in ['بدون', 'خفيف', 'متوسط', 'قوي', 'أسود', 'كحلي']) {
      final f = find.text(lbl);
      if (f.evaluate().isEmpty) {
        print('MISSING $lbl');
        continue;
      }
      final tb = t.getRect(f);
      final chip = t.getRect(find.ancestor(
          of: f, matching: find.byType(V3Pressable)).first);
      print('$lbl text=$tb chip=$chip');
    }
  });
}
