import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/main.dart';
import '_shots.dart' show loadFonts;

void main() {
  testWidgets('boot then open the Bible tab', (t) async {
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
    });
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: const EngilifyApp()));
    for (var i = 0; i < 40; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pump(const Duration(milliseconds: 200));
    }
    print('BGID=${AppState.bgId.value}');
    // التاب التانية (الكتاب المقدس) في البار السفلي.
    final bible = find.text('الكتاب المقدس');
    if (bible.evaluate().isNotEmpty) {
      await t.tap(bible.last, warnIfMissed: false);
      for (var i = 0; i < 20; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await t.pump(const Duration(milliseconds: 200));
      }
    } else {
      print('NO BIBLE TAB FOUND');
    }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/nav-books.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
  });
}
