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
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> shot(WidgetTester t, String file, Widget screen,
      {Future<void> Function()? seed}) async {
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
    FlutterError.onError = (d) { print('WIDGET-ERROR: ${d.exception}'); };
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      if (seed != null) await seed();
    });
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: host(screen)));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 2200));
    });
    for (var i = 0; i < 16; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$file').writeAsBytesSync(bd!.buffer.asUint8List());
    });
  }

  testWidgets('settings', (t) async {
    await shot(t, 'glass-settings.png', const V3SettingsPage());
  });

  testWidgets('bookmarks', (t) async {
    await shot(t, 'glass-bookmarks.png', const V3BookmarksPage(), seed: () async {
      for (final r in ['مزامير 23:1', 'يوحنا 3:16', 'رومية 8:28', 'متى 5:9']) {
        if (!AppState.bookmarks.contains(r)) AppState.bookmarks.add(r);
      }
    });
  });

  testWidgets('reader', (t) async {
    await shot(t, 'glass-reader.png',
        const V3ReaderPage(bookIndex: 42, chapter: 3, startVerse: 16));
  });
}
