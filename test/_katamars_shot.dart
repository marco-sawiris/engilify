// رندر شاشات القطمارس الجديدة من داتا katamars المحلية (٢٦/١٢).
// الشاشات التلاتة في تيست واحد عشان الكومبايل يحصل مرة واحدة.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/local_content.dart';
import 'package:engilify/newui/katameros_screen.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('katamars-shots', (t) async {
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

    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });

    Future<void> capture(Widget screen, String name, {int waitMs = 1600}) async {
      final key = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: key, child: host(screen)));
      for (var i = 0; i < 16; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
      await t.runAsync(() async {
        await Future<void>.delayed(Duration(milliseconds: waitMs));
      });
      for (var i = 0; i < 16; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await boundary.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
      // ignore: avoid_print
      print('SHOT $name ok');
    }

    await capture(
        const KatamerosMonthNxScreen(
            entryId: 'kd-01', title: 'قطمارس أيام توت'),
        'kat-month');
  });
}
