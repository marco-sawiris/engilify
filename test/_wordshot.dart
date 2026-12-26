// رندر إثبات تظليل الكلمة بخلفية على مزمور ١ (طلب ماركو ٢٦/١٢).
import 'dart:convert';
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
import 'package:engilify/newui/v3/reader_v3.dart';
import 'package:engilify/word_timings.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('word-bg', (t) async {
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
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR: ${d.exception}');
    };
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      Bible.setTranslation('vd');
    });
    V3ReaderPage.debugTimings = WordTimings.fromJson(
        (jsonDecode(File('assets/timings/ibrahim-psalms.json')
                .readAsStringSync()) as Map)['PSA1']);
    V3ReaderPage.debugPlayMs = 6000;
    AppState.syncHighlight.value = 2;
    AppState.syncColor.value = 0xFF20C7E8;
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(const V3ReaderPage(bookIndex: 18, chapter: 1))));
    for (var i = 0; i < 25; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 3.0);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    File('test/shots/word-bg.png').writeAsBytesSync(bd!.buffer.asUint8List());
    // ignore: avoid_print
    print('SHOT ok');
  });
}
