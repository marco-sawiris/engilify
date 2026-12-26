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
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/live_pages.dart' show V3KatamerosPage;
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('final-shots', (t) async {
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

    Future<void> cap(Widget screen, String name,
        {int drags = 0, double step = 700}) async {
      final key = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: key, child: host(screen)));
      for (var i = 0; i < 14; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 1400));
      });
      for (var i = 0; i < 14; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
      for (var d = 0; d < drags; d++) {
        await t.drag(find.byType(SingleChildScrollView).first, Offset(0, -step));
        await t.pump();
        await t.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await t.pump();
      }
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await boundary.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
      print('SHOT $name ok');
    }

    await cap(const V3KatamerosPage(), 'kat-readings');
  });
}
