// رندر قايمة المنجلية + قراءة من دلل أسبوع الآلام بالعمودين (٢٦/١٢).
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
import 'package:engilify/newui/module_screen.dart' show NxModuleScreen;
import 'package:engilify/screens/psalmody_screen.dart' show PsalmodyEntryScreen;
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(WidgetTester t, Widget screen, String name,
      {int waitMs = 1400, double scroll = 0}) async {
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
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR: ${d.exception}');
    };
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });
    await t.pumpWidget(RepaintBoundary(key: key, child: host(screen)));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(Duration(milliseconds: waitMs));
    });
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    if (scroll > 0) {
      await t.drag(find.byType(Scrollable).first, Offset(0, -scroll));
      await t.pump();
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 700));
      });
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
    }
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 3.0);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
    // ignore: avoid_print
    print('SHOT $name ok');
  }

  testWidgets('psalmody-list-end', (t) async {
    await shot(t, NxModuleScreen(module: ContentRegistry.byId('psalmody')),
        'ps-list-end', scroll: 9000);
  });

  testWidgets('psalmody-read-paired', (t) async {
    final mod = ContentRegistry.byId('psalmody');
    final e = mod.entries.firstWhere((x) => x.id == 'ps-55');
    await shot(t, PsalmodyEntryScreen(entry: e, initialIndex: 2), 'ps-read-paired');
  });
}
