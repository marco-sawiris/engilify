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
import 'package:engilify/newui/v3/liturgy_read_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  testWidgets('agpeya read', (t) async {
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
      await Future<void>.delayed(const Duration(milliseconds: 2000));
    });
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    // وين زرار «التالي» بالظبط؟
    for (final lbl in ['التالي', 'السابق']) {
      final f = find.text(lbl);
      if (f.evaluate().isEmpty) {
        print('MISSING $lbl');
      } else {
        print('$lbl rect=${t.getRect(f.first)}');
      }
    }
    print('screen=360x780  navInsetBottom=48dp  so content must end above y=732');
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/agread.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT agread.png');
  });

  testWidgets('liturgy doc read', (t) async {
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
    final key = GlobalKey();
    const secs = [
      V3DocSection('القسم الأول', [('عنوان', ['سطر أول من النص.', 'سطر تاني.'])]),
      V3DocSection('القسم التاني', [('عنوان', ['سطر أول من النص.', 'سطر تاني.'])]),
    ];
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(const V3DocReadPage(title: 'صلاة تجريبية', sections: secs))));
    await t.pump(const Duration(milliseconds: 200));
    for (var i = 0; i < 16; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    for (final lbl in ['التالي', 'السابق']) {
      final f = find.text(lbl);
      print(f.evaluate().isEmpty ? 'MISSING $lbl' : '$lbl rect=${t.getRect(f.first)}');
    }
    print('SHOT liturgyread.png');
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/liturgyread.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
  });
}
