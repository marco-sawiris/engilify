import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/newui/v3/font_sheet_v3.dart';
import 'package:engilify/newui/v3/heroes_v3.dart';
import 'package:engilify/newui/v3/v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

Future<GlobalKey> boot(WidgetTester t, Future<void> Function(BuildContext) open) async {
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
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(Scaffold(
        backgroundColor: const Color(0xFF0A1526),
        body: Builder(
          builder: (c) => Center(
            child: TextButton(
              onPressed: () => open(c),
              child: const Text('فتح'),
            ),
          ),
        ),
      )),
    ));
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });
  await t.pump(const Duration(milliseconds: 200));
  await t.tap(find.text('فتح'));
  await t.pump();
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 700)));
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
  return key;
}

Future<void> capture(WidgetTester t, GlobalKey key, String name) async {
  final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final img = await b.toImage(pixelRatio: 3.0);
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
  print('SHOT $name ok');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('settings modal', (t) async {
    final key = await boot(t, (c) => showModalBottomSheet<void>(
          context: c,
          backgroundColor: const Color(0xFF0F1B2E),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
          builder: (_) => const Directionality(
            textDirection: TextDirection.rtl,
            child: V3HeroSettingsSheet(),
          ),
        ));
    await capture(t, key, 'hero_settings');
  });

  testWidgets('font modal', (t) async {
    final key = await boot(t, (c) => showV3FontSheet(c));
    await capture(t, key, 'hero_font');
  });
}
