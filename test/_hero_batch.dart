import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/heroes_content.dart';
import 'package:engilify/newui/v3/heroes_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

Future<void> _capture(WidgetTester t, GlobalKey key, String name) async {
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final img = await boundary.toImage(pixelRatio: 3.0);
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
  print('SHOT $name ok');
}

Future<GlobalKey> _boot(WidgetTester t, {bool collapsed = false}) async {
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
  FlutterError.onError = (d) => print('WIDGET-ERROR: ${d.exception}');

  late List<HeroEpisode> eps;
  await t.runAsync(() async {
    await loadFonts();
    await AppState.init();
    await Bible.load();
    eps = await HeroesContent.load('heroines');
  });
  final ep = eps.firstWhere((e) => e.title.trim() == 'حواء');
  final key = GlobalKey();
  await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(V3HeroStoryPage(episode: ep, debugCollapsed: collapsed))));
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
  await t.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
  });
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
  return key;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('open + settings', (t) async {
    final key = await _boot(t);
    await _capture(t, key, 'hero_open');
    await t.tap(find.byIcon(Icons.palette_outlined), warnIfMissed: false);
    await t.pump();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 700)));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    await _capture(t, key, 'hero_settings');
  });

  testWidgets('collapsed + font', (t) async {
    final key = await _boot(t, collapsed: true);
    await _capture(t, key, 'hero_collapsed');
    await t.tap(find.byIcon(Icons.text_fields_rounded), warnIfMissed: false);
    await t.pump();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 700)));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    await _capture(t, key, 'hero_font');
  });
}
