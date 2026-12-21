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

// مرشحين ماركو — للتجربة في الرندر بس، مش مضافين للتطبيق.
const cands = <String, int>{
  '20C7E8': 0xFF20C7E8, // لبني
  '123FCE': 0xFF123FCE, // أزرق
  '071B3B': 0xFF071B3B, // كحلي
};

void main() {
  for (final e in cands.entries) {
    testWidgets('cand-${e.key}', (t) async {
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
        AppState.backgrounds = [
          ...AppState.backgrounds,
          BgTheme(id: 'cand-${e.key}', label: e.key, color: Color(e.value)),
        ];
        AppState.setBg('cand-${e.key}');
      });
      final key = GlobalKey();
      await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(const V3ReaderPage(bookIndex: 0, chapter: 1)),
      ));
      for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
      await t.runAsync(() async {
        final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 2.0);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        File('test/shots/color-${e.key}.png').writeAsBytesSync(bd!.buffer.asUint8List());
      });
      print('SHOT color-${e.key}.png');
    });
  }
}
