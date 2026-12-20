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
import 'package:engilify/newui/v3/search_page_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> shot(WidgetTester t, String file, Widget screen,
      {String label = ''}) async {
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
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$file').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $file');
  }

  final screens = <String, Widget Function()>{
    'home': () => const V3HomePage(),
    'books': () => const V3BooksPage(),
    'books-ot': () => const V3BooksPage(tab: 0),
    'reader': () => const V3ReaderPage(bookIndex: 0, chapter: 1),
    'agpeya': () => const V3AgpeyaPage(),
    'readings': () => const V3ReadingsPage(),
    'katameros': () => const V3KatamerosPage(),
    'synaxarium': () => const V3SynaxariumPage(),
    'calendar': () => const V3CalendarPage(),
    'mangalia': () => const V3MangaliaPage(),
    'more': () => const V3MorePage(),
    'bookmarks': () => const V3BookmarksPage(),
    'progress': () => const V3ProgressPage(),
    'stats': () => const V3StatsPage(),
    'plan': () => const V3PlanPage(),
    'settings': () => const V3SettingsPage(),
    'about': () => const V3AboutPage(),
    'search': () => const V3SearchPage(),
  };
  for (final e in screens.entries) {
    testWidgets(e.key, (t) async {
      await shot(t, 'audit-${e.key}.png', e.value(), label: e.key);
    });
  }
}
