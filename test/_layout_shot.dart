// رندر إثبات: الطريقة المختارة في شريط أشكال العرض بتبقى آخر واحدة في الصف.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shoot(WidgetTester t, String layout,
      {bool toEnd = false}) async {
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR $layout: ${d.exception}');
    };
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      AppState.setBooksLayout(layout);
    });
    await t.pumpWidget(RepaintBoundary(
        key: key, child: host(const V3BooksPage(tab: 1))));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    if (toEnd) {
      for (var k = 0; k < 6; k++) {
        await t.drag(find.byType(Scrollable).first, const Offset(0, -1200));
        await t.pump();
        await t.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 300));
        });
        for (var i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 90));
        }
      }
    }
    t.takeException();
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      final f = toEnd ? 'lay-$layout-end' : 'lay-$layout';
      File('test/shots/$f.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    // ignore: avoid_print
    print('SHOT lay-$layout.png${toEnd ? ' end' : ''}');
  }

  for (final k in ['compact', 'list', 'squares', 'grid']) {
    testWidgets('lay-$k', (t) async => shoot(t, k));
    testWidgets('end-$k', (t) async => shoot(t, k, toEnd: true));
  }

  // صفحة التقدّم: صور الكتب بتملا المربع من غير شرايط سودة.
  testWidgets('prog', (t) async {
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR prog: ${d.exception}');
    };
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      for (final c in [1, 2, 3, 4]) {
        AppState.markRead(42, c);
      }
      AppState.markRead(43, 1);
    });
    await t.pumpWidget(RepaintBoundary(
        key: key, child: host(const V3ProgressPage())));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    t.takeException();
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/lay-progress.png')
          .writeAsBytesSync(bd!.buffer.asUint8List());
    });
    // ignore: avoid_print
    print('SHOT lay-progress.png');
  });
}
