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
import 'package:engilify/widgets.dart' show VideoBackdrop;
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
    });
  }

  Future<void> shot(WidgetTester t, GlobalKey key, String name) async {
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await t.pump(const Duration(milliseconds: 60));
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  Future<void> run(WidgetTester t, String name, int dim) async {
    await boot(t);
    VideoBackdrop.showDiagnostics = false;
    await t.runAsync(() async {
      AppState.setBg('v-appglow');
      AppState.setBgDim(dim);
    });
    var bi = Bible.indexOfBook('متى');
    if (bi < 0) bi = 39;
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key, child: host(V3ReaderPage(bookIndex: bi, chapter: 5))));
    for (var i = 0; i < 30; i++) { await t.pump(const Duration(milliseconds: 90)); }
    print('DIM ' + AppState.bgDim.value.toString());
    await shot(t, key, name);
  }

  testWidgets('vidtext-default', (t) async => run(t, 'vidtext-default.png', 0));
  testWidgets('vidtext-strong', (t) async => run(t, 'vidtext-strong.png', 3));
}
