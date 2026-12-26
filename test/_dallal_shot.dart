// بعد الإصلاح: سبت لعازر بيفتح النص على طول، وكارت «كمّل من الجزء ١» (٢٦/١٢).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/liturgy_content.dart';
import 'package:engilify/newui/v3/liturgy_read_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('dallal-after', (t) async {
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

    late List<LiturgySection> laz;
    late List<LiturgySection> sagda;
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      final days = await LiturgyContent.days();
      laz = await LiturgyContent.sections(
          days.firstWhere((d) => d.id == 'lazarus').file);
      sagda = await LiturgyContent.sections(LiturgyContent.sagda);
      print('SECTIONS lazarus=${laz.length} sagda=${sagda.length}');
    });

    Future<void> cap(Widget screen, String name) async {
      final key = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: key, child: host(screen)));
      for (var i = 0; i < 16; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      });
      for (var i = 0; i < 16; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await boundary.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
      print('SHOT $name ok');
    }

    await cap(
        V3DocListPage(
          title: 'سبت لعازر',
          sub: 'دلل أسبوع الآلام',
          posKey: 'dallal-lazarus',
          load: () async => docFromLiturgy(laz),
        ),
        'dallal-after-lazarus');
  });
}
