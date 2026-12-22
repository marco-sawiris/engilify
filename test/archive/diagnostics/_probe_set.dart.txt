import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart' show ContentRegistry;
import 'package:engilify/newui/v3/live_pages.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> boot(WidgetTester t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
    t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) { print('WIDGET-ERROR: ${d.exception}'); };
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });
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

  testWidgets('settings', (t) async {
    await boot(t);
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: host(const V3SettingsPage())));
    for (var i = 0; i < 14; i++) { await t.pump(const Duration(milliseconds: 80)); }
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 1800)));
    for (var i = 0; i < 6; i++) { await t.pump(const Duration(milliseconds: 80)); }
    await shoot(t, key, 'set-top.png');
    final lv = find.byType(Scrollable).first;
    await t.drag(lv, const Offset(0, -700));
    for (var i = 0; i < 8; i++) { await t.pump(const Duration(milliseconds: 60)); }
    await shoot(t, key, 'set-mid.png');
    await t.drag(lv, const Offset(0, -900));
    for (var i = 0; i < 8; i++) { await t.pump(const Duration(milliseconds: 60)); }
    await shoot(t, key, 'set-bot.png');
  });

  for (final id in ['psalmody', 'khulagy']) {
    testWidgets('mod-$id', (t) async {
      await boot(t);
      final key = GlobalKey();
      await t.pumpWidget(RepaintBoundary(
          key: key,
          child: host(V3ModulePage(
              module: ContentRegistry.modules.firstWhere((m) => m.id == id)))));
      for (var i = 0; i < 14; i++) { await t.pump(const Duration(milliseconds: 80)); }
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 1800)));
      for (var i = 0; i < 6; i++) { await t.pump(const Duration(milliseconds: 80)); }
      await shoot(t, key, 'mod-$id.png');
    });
  }
}
