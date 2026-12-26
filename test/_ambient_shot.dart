// رندر شيت الأصوات المحيطة مع «شورية» مختار (طلب ماركو ٢٦/١٢).
import 'dart:async';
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
import 'package:engilify/newui/v3/reader_tools_v3.dart';
import 'package:engilify/newui/v3/reader_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ambient-shot', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final ch in const [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
    ]) {
      m.setMockMethodCallHandler(MethodChannel(ch), (c) async => null);
    }
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
    t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR: ${d.exception}');
    };
    final key = GlobalKey();
    late BuildContext pageCtx;
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      Bible.setTranslation('vd');
    });
    AppState.setAmbient('none');
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(Builder(builder: (c) {
          pageCtx = c;
          return const V3ReaderPage(bookIndex: 18, chapter: 1);
        }))));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      unawaited(showV3AmbientSheet(pageCtx));
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    // ignore: avoid_print
    print('CARDS: ${AppState.ambients.map((a) => a.label).join(' | ')}');
    final card = find.text('شورية');
    // ignore: avoid_print
    print('FOUND: ${card.evaluate().length}');
    await t.tap(card.first, warnIfMissed: false);
    for (var i = 0; i < 15; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    // ignore: avoid_print
    print('ACTIVE: ${AppState.ambientId.value} SECOND: ${AppState.ambientSecond.value}');
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 3.0);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    File('test/shots/ambient-shuriya.png')
        .writeAsBytesSync(bd!.buffer.asUint8List());
    // ignore: avoid_print
    print('SHOT ok');
  });
}
