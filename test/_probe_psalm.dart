import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/agpeya_content.dart';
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
      AppState.setBg('c-navy2');
    });
  }

  Future<void> shot(WidgetTester t, GlobalKey key, String name) async {
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  testWidgets('agpeya-psalm', (t) async {
    await boot(t);
    final entries = ContentRegistry.byId('agpeya').entries;
    final hour = entries.first;
    var idx = 0;
    await t.runAsync(() async {
      final secs = await AgpeyaContent.sections(hour.id) ?? const [];
      final k = secs.indexWhere((s) => s.title.contains('مزمور'));
      if (k >= 0) idx = k;
      for (var j = 0; j < secs.length; j++) {
        if (secs[j].title.contains('مزمور')) print('SEC $j ${secs[j].title}');
      }
      print('SECTIONS ${secs.length} idx $idx');
    });
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(V3AgpeyaReadPage(
          entryId: hour.id, title: hour.title, startSection: idx)),
    ));
    for (var i = 0; i < 24; i++) { await t.pump(const Duration(milliseconds: 90)); }
    print('HDR ' +
        t
            .widgetList<Text>(find.byType(Text))
            .map((w) => w.data ?? '')
            .where((s) => s.contains('جزء'))
            .join('|'));
    await shot(t, key, 'psalm-agpeya.png');
  });

  testWidgets('bible-psalms', (t) async {
    await boot(t);
    var bi = Bible.indexOfBook('مزامير');
    print('PSINDEX $bi ${Bible.books.length}');
    if (bi < 0) {
      for (var k = 0; k < Bible.books.length; k++) {
        if (Bible.books[k].name.contains('زامير')) { bi = k; break; }
      }
      print('PSINDEX2 $bi');
    }
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(V3ReaderPage(bookIndex: bi < 0 ? 0 : bi, chapter: 23)),
    ));
    for (var i = 0; i < 24; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await shot(t, key, 'psalm-bible.png');
  });
}
