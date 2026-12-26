import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/content/heroes_content.dart';
import 'package:engilify/newui/v3/heroes_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('hero now', (t) async {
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
      eps = await HeroesContent.load('heroines');
    });
    final ep = eps.firstWhere((e) => e.title.trim() == 'حواء');
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key, child: host(V3HeroStoryPage(episode: ep))));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1300));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    Future<void> cap(String n) async {
      final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$n.png').writeAsBytesSync(bd!.buffer.asUint8List());
      print('SHOT $n ok');
    }
    await cap('hero_now');
    await t.tap(find.byIcon(Icons.palette_outlined), warnIfMissed: false);
    await t.pump();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    await cap('hero_top_sheet');
  });
}
