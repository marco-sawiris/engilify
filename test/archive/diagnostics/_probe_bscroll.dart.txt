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
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> shot(WidgetTester t, String file, Widget screen,
      {int drags = 0, double dragBy = 900}) async {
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
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(const V3BooksPage()),
    ));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    for (var d = 0; d < drags; d++) {
      await t.drag(find.byType(Scrollable).first, Offset(0, -dragBy));
      await t.pump();
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 400)));
      await t.pump(const Duration(milliseconds: 300));
    }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$file').writeAsBytesSync(bd!.buffer.asUint8List());
    });
  }

  testWidgets('bs1 books scroll end', (t) async {
    await shot(t, 'bs1-books-end.png', const V3BooksPage(), drags: 8);
  });

  testWidgets('bs2 books top', (t) async {
    await shot(t, 'bs2-books-top.png', const V3BooksPage());
  });
}
