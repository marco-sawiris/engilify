import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/screens/psalmody_screen.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<GlobalKey> boot(WidgetTester t, Widget screen, String label) async {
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
    FlutterError.onError = (d) { print('WIDGET-ERROR[$label]: ${d.exception}'); };
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();

    });
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: host(screen)));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    });
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    return key;
  }

  Future<void> shoot(WidgetTester t, GlobalKey key, String name) async {
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  testWidgets('home', (t) async {
    final k = await boot(t, const V3HomePage(), 'home');
    await shoot(t, k, 'g2-home.png');
  });

  testWidgets('home-pressed', (t) async {
    final k = await boot(t, const V3HomePage(), 'home-pressed');
    // دوس وامسك على أول كارت (زرار الاستماع) عشان التصوير يبان حركة الضغط.
    final btn = find.textContaining('استمع للآية');
    if (btn.evaluate().isNotEmpty) {
      final g = await t.startGesture(t.getCenter(btn.first));
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 40));
      }
      await shoot(t, k, 'g2-home-pressed.png');
      await g.up();
    } else {
      print('MISSING listen button');
    }
  });

  testWidgets('reader', (t) async {
    final k = await boot(t, const V3ReaderPage(bookIndex: 0, chapter: 1), 'reader');
    await shoot(t, k, 'g2-reader.png');
  });

  testWidgets('psalmody', (t) async {
    final k = await boot(t, PsalmodyScreen(module: ContentRegistry.byId('psalmody')), 'psalmody');
    await shoot(t, k, 'g2-psalmody.png');
  });
}
