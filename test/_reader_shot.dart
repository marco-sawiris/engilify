// رندر إثبات: هيدر القارئ (سفر + أصحاح زرارين) وصف الأدوات بفواصل، وشيت
// الأصحاحات اللي زرار الأصحاح بيفتحه.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/v3.dart' show V3PillHead;
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shoot(WidgetTester t, String name,
      {String? tap, bool scroll = false, bool collapsed = false}) async {
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR $name: ${d.exception}');
    };
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
    });
    await t.pumpWidget(RepaintBoundary(
        key: key, child: host(const V3ReaderPage(bookIndex: 42, chapter: 8))));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    if (scroll) {
      await t.dragFrom(const Offset(180, 430), const Offset(0, -320));
      await t.pump();
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
    }
    if (collapsed) {
      await t.tap(find.byKey(const ValueKey('player_collapse')),
          warnIfMissed: false);
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
    }
    if (tap != null) {
      final f = find.byType(V3PillHead);
      if (f.evaluate().length > 1) {
        await t.tap(f.last, warnIfMissed: false);
        await t.pump();
        await t.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 1200));
        });
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 90));
        }
      } else {
        // ignore: avoid_print
        print('TAP-MISS $tap');
      }
    }
    t.takeException();
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    // ignore: avoid_print
    print('SHOT $name.png');
  }

  testWidgets('rd-top', (t) async => shoot(t, 'rd-top'));
  testWidgets('rd-scrolled', (t) async => shoot(t, 'rd-scrolled', scroll: true));
  testWidgets('rd-chapters', (t) async =>
      shoot(t, 'rd-chapters', tap: 'الأصحاح'));
  testWidgets('rd-collapsed',
      (t) async => shoot(t, 'rd-collapsed', collapsed: true));
}
