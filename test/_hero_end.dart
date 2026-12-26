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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('hero end', (t) async {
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

    late List<HeroEpisode> eps;
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      eps = await HeroesContent.load('heroines');
    });
    final ep = eps.firstWhere((e) => e.title.trim() == 'حواء');

    final key = GlobalKey();
    await t.pumpWidget(
        RepaintBoundary(key: key, child: host(V3HeroStoryPage(episode: ep))));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }

    // انزل لآخر القايمة
    final sc = find.descendant(
        of: find.byType(ListView).first, matching: find.byType(Scrollable));
    final pos = t.state<ScrollableState>(sc).position;
    print('MAXSCROLL ${pos.maxScrollExtent}  VIEWPORT ${pos.viewportDimension}');
    pos.jumpTo(pos.maxScrollExtent);
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
    print('AT ${pos.pixels}');

    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 3.0);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    File('test/shots/hero-end.png').writeAsBytesSync(bd!.buffer.asUint8List());
    print('SHOT hero-end ok');
  });
}
