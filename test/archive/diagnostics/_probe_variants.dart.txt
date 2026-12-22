import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/home_variants.dart';
import '_shots.dart' show loadFonts;

const _pill = 'الثاني الأحد من كيهك — 20 ديسمبر';
const _contTitle = 'المزامير — الأصحاح 23';
const _contMeta = 'الأصحاح 23 من 150';

/// رقم كبير واضح فوق الرندر عشان ماركو يعرف النسخة من نظرة.
Widget _badge(String n) => Positioned(
      left: 14,
      top: 150,
      child: Container(
        width: 62,
        height: 62,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xCC000000),
          border: Border.all(color: const Color(0x88FFFFFF), width: 1.4),
        ),
        child: Text(n,
            style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 34,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
      ),
    );

void main() {
  Future<void> shot(
      WidgetTester t, String file, String n, Widget Function(String verse) build) async {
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
    FlutterError.onError = (d) {};
    var verse = '';
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      final bi = Bible.indexOfBook('المزامير');
      verse = '«${Bible.books[bi].chapters[22][0]}»';
    });
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Stack(children: [build(verse), _badge(n)]),
      ),
    ));
    await t.pump(const Duration(milliseconds: 200));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 350));
    });
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$file').writeAsBytesSync(bd!.buffer.asUint8List());
    });
  }

  testWidgets('h1 variant 1', (t) async {
    await shot(t, 'h1.png', '1', (v) => V3Home(
          datePill: _pill,
          verse: v,
          verseRef: 'مز 23:1',
          continueTitle: _contTitle,
          continueMeta: _contMeta,
          continueProgress: 0.15,
        ));
  });

  testWidgets('h2 variant 2', (t) async {
    await shot(t, 'h2.png', '2', (v) => V3HomeV2(
          datePill: _pill,
          verse: v,
          verseRef: 'مز 23:1',
          continueTitle: _contTitle,
          continueMeta: _contMeta,
          continueProgress: 0.15,
        ));
  });

  testWidgets('h3 variant 3', (t) async {
    await shot(t, 'h3.png', '3', (v) => V3HomeV3(
          datePill: _pill,
          verse: v,
          verseRef: 'مز 23:1',
          continueTitle: _contTitle,
          continueMeta: _contMeta,
          continueProgress: 0.15,
        ));
  });
}
