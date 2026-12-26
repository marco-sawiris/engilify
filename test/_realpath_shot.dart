// من تاب المنجلية نفسه: دلل أسبوع الآلام → قايمة → قارئ (٢٦/١٢).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart' show V3MangaliaPage;
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('real-path', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
    t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    var errs = 0;
    FlutterError.onError = (d) {
      errs++;
      if (errs > 4) return;
      final txt = d.toString();
      print('WIDGET-ERROR: ${txt.length > 400 ? txt.substring(0, 400) : txt}');
    };

    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });

    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: host(const V3MangaliaPage())));
    await settle(t);

    Future<void> cap(String name) async {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await boundary.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
      print('SHOT $name ok errors=$errs');
    }

    // المنجلية → الإبصلمودية السنوية → ذكصولوجيات المناسبات والأعياد
    await t.tap(find.text('الإبصلمودية السنوية').first);
    await settle(t);
    await t.tap(find.text('ذكصولوجيات المناسبات والأعياد').first);
    await settle(t);

    for (var d = 0; d < 40; d++) {
      await t.drag(find.byType(SingleChildScrollView).first, const Offset(0, -700));
      await t.pump();
    }
    await settle(t);
    await cap('real-ps08-bottom');
  });
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 90));
  }
  await t.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
  });
  for (var i = 0; i < 14; i++) {
    await t.pump(const Duration(milliseconds: 90));
  }
}
