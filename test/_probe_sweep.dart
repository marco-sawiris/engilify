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
import 'package:engilify/newui/v3/library_v3.dart';
import 'package:engilify/newui/v3/search_page_v3.dart';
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
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  final screens = <String, Widget Function()>{
    'bookmarks': () => const V3Bookmarks(),
    'search': () => const V3SearchPage(),
    'home': () => const V3HomePage(),
    'agpeya': () => const V3AgpeyaPage(),
    'settings': () => const V3SettingsPage(),
    'plan': () => const V3Plan(plans: [
          ('الخطة السنوية', 'الكتاب المقدس في سنة', 365),
          ('العهد الجديد في ٩٠ يوم', '٩٠ يوم · إنجيل + رسائل', 90),
          ('المزامير في شهر', '٣٠ يوم · مزمور كل يوم', 30),
        ]),
    'calendar': () => const V3CalendarPage(),
    'readings': () => const V3ReadingsPage(tab: 0),
  };

  for (final e in screens.entries) {
    testWidgets('sweep-${e.key}', (t) async {
      await boot(t);
      final key = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: key, child: host(e.value())));
      // نستنى الخلفية تتحمّل قبل أول لقطة (كانت بتطلع رمادي في الرندر).
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 1800));
      });
      for (var i = 0; i < 20; i++) { await t.pump(const Duration(milliseconds: 90)); }
      await shot(t, key, 'sw-${e.key}.png');
    });
  }
}
