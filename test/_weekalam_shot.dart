// قايمة «دلل أسبوع الآلام» من نفس مصدر الريجستري (٢٦/١٢).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/module_screen.dart' show NxPsalmodyScreen;
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('week-alam-list', (t) async {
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
    FlutterError.onError = (d) => print('WIDGET-ERROR: ${d.exception}');

    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });

    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key, child: host(const NxPsalmodyScreen(category: 'week_alam'))));
    for (var i = 0; i < 16; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1600));
    });
    for (var i = 0; i < 16; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 3.0);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    File('test/shots/week-alam-list.png')
        .writeAsBytesSync(bd!.buffer.asUint8List());
    print('SHOT week-alam-list ok');
  });
}
