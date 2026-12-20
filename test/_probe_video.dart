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
import 'final_test.dart' show host;

void main() {
  testWidgets('probe', (t) async {
    final key = GlobalKey();
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(RepaintBoundary(key: key, child: host(const V3SettingsPage())));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    for (var i = 0; i < 14; i++) { await t.pump(const Duration(milliseconds: 60)); }
    final sw = Stopwatch()..start();
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 33));
      final s1 = sw.elapsedMilliseconds;
      final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final bytes = await t.runAsync(() async {
        final img = await b.toImage(pixelRatio: 1.5);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        img.dispose();
        return bd!.buffer.asUint8List();
      });
      final s2 = sw.elapsedMilliseconds;
      File('/tmp/probe_s$i.png').writeAsBytesSync(bytes!);
      // ignore: avoid_print
      print('frame $i: capture ${s2 - s1}ms total ${sw.elapsedMilliseconds}ms bytes ${bytes.length}');
    }
  });
}
