import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/newui/v3/font_sheet_v3.dart';
import 'package:engilify/newui/v3/heroes_v3.dart';
import 'package:engilify/newui/v3/v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

Future<void> shot(WidgetTester t, String name, Widget w) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = const Size(1080, 2340);
  t.view.devicePixelRatio = 3.0;
  t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
  t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
  addTearDown(t.view.reset);
  final prev = FlutterError.onError;
  addTearDown(() => FlutterError.onError = prev);
  FlutterError.onError = (d) => print('WIDGET-ERROR: ${d.exception}');
  final key = GlobalKey();
  await t.runAsync(() async {
    await loadFonts();
    await AppState.init();
    await t.pumpWidget(RepaintBoundary(key: key, child: host(w)));
    await Future<void>.delayed(const Duration(milliseconds: 900));
  });
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final img = await boundary.toImage(pixelRatio: 3.0);
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
  print('SHOT $name ok');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('settings', (t) async {
    await shot(
        t,
        'hero_settings',
        const Scaffold(
            backgroundColor: Color(0xFF0F1B2E),
            body: V3HeroSettingsSheet()));
  });

  testWidgets('font', (t) async {
    await shot(t, 'hero_font',
        Scaffold(backgroundColor: V3.ground, body: const V3FontSheet()));
  });
}
