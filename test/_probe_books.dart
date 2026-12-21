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
import 'package:engilify/newui/v3/v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  testWidgets('bible-books-sheet', (t) async {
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
      AppState.setBg('c-navy2');
    });
    var bi = Bible.indexOfBook('مزامير');
    if (bi < 0) {
      for (var k = 0; k < Bible.books.length; k++) {
        if (Bible.books[k].name.contains('زامير')) { bi = k; break; }
      }
    }
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(V3ReaderPage(bookIndex: bi < 0 ? 0 : bi, chapter: 23)),
    ));
    for (var i = 0; i < 24; i++) { await t.pump(const Duration(milliseconds: 90)); }
    print('PILL ' + t.widgetList(find.byType(V3PillHead)).length.toString());
    await t.tap(find.byType(V3PillHead));
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await t.pump(const Duration(milliseconds: 60));
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/bible-books.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT bible-books.png');
  });
}
