import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  testWidgets('agpeya selection', (t) async {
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
        key: key,
        child: host(const V3AgpeyaReadPage(
            entryId: 'agpeya-sext', title: 'صلاة الساعة السادسة'))));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/agsel-0.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT agsel-0.png (before)');
    // ضغطة مطوّلة جوه كارت النص
    await t.longPressAt(const Offset(180, 235));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    print('sel bar present: ${find.text('نسخ').evaluate().isNotEmpty}');
    print('share btn: ${find.text('مشاركة').evaluate().isNotEmpty}');
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/agsel-1.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT agsel-1.png (selected)');
  });
}
