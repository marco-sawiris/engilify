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
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> boot(WidgetTester t) async {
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
    });
  }

  Future<void> shot(WidgetTester t, GlobalKey key, String name) async {
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await t.pump(const Duration(milliseconds: 60));
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  testWidgets('bible-player-row', (t) async {
    await boot(t);
    await t.runAsync(() async { AppState.setBg('c-navy2'); });
    var bi = Bible.indexOfBook('متى');
    if (bi < 0) bi = 39;
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key, child: host(V3ReaderPage(bookIndex: bi, chapter: 1))));
    for (var i = 0; i < 24; i++) { await t.pump(const Duration(milliseconds: 90)); }
    print('OPTSBTN ' + t.widgetList(find.text('خيارات')).length.toString());
    await shot(t, key, 'row-bible.png');
  });

  testWidgets('agpeya-player-row', (t) async {
    await boot(t);
    await t.runAsync(() async { AppState.setBg('c-navy2'); });
    final hour = ContentRegistry.byId('agpeya').entries.first;
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key, child: host(V3AgpeyaReadPage(entryId: hour.id, title: hour.title))));
    for (var i = 0; i < 24; i++) { await t.pump(const Duration(milliseconds: 90)); }
    print('OPTSBTN2 ' + t.widgetList(find.text('خيارات')).length.toString());
    await shot(t, key, 'row-agpeya.png');
  });

  testWidgets('ink-dark-bg', (t) async {
    await boot(t);
    await t.runAsync(() async {
      AppState.setBg('c-navy2');
      AppState.setVerseColor(0xFFF3E7CE);
    });
    final hour = ContentRegistry.byId('agpeya').entries.first;
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key, child: host(V3AgpeyaReadPage(entryId: hour.id, title: hour.title))));
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.tap(find.text('الخط').first);
    for (var i = 0; i < 24; i++) { await t.pump(const Duration(milliseconds: 90)); }
    print('INKS ' + t.widgetList(find.byKey(const ValueKey('fs_ink_0'))).length.toString());
    await shot(t, key, 'ink-dark.png');
  });

  testWidgets('ink-light-bg', (t) async {
    await boot(t);
    await t.runAsync(() async {
      AppState.setVerseColor(0xFFF3E7CE);
      AppState.setBg('c-white');
    });
    print('INKNOW ' + AppState.verseColor.value.toString());
    final hour = ContentRegistry.byId('agpeya').entries.first;
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key, child: host(V3AgpeyaReadPage(entryId: hour.id, title: hour.title))));
    for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.tap(find.text('الخط').first);
    for (var i = 0; i < 24; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await shot(t, key, 'ink-light.png');
  });
}
