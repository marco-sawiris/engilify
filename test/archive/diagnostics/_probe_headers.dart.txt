import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/coptic_v3.dart';
import 'package:engilify/newui/v3/liturgy_v3.dart';
import 'package:engilify/newui/v3/search_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> run(WidgetTester t, String name, Widget page) async {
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
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: host(page)));
    for (var i = 0; i < 14; i++) { await t.pump(const Duration(milliseconds: 80)); }
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 1800)));
    for (var i = 0; i < 6; i++) { await t.pump(const Duration(milliseconds: 80)); }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name');
  }

  testWidgets('synax', (t) async => run(
      t,
      'hdr-synax.png',
      const V3Synaxarium(datePill: '12 كيهك 1743', memorials: [
        'التذكار الشهري لرئيس الملائكة الجليل ميخائيل',
        'نياحة القديسة تكلا'
      ], entries: [
        ('التذكار الشهري لرئيس الملائكة الجليل ميخائيل',
            'في مثل هذا اليوم تحتفل الكنيسة بتذكار رئيس جند السماء.')
      ])));
  testWidgets('liturgy', (t) async => run(
      t,
      'hdr-liturgy.png',
      const V3Liturgy(title: 'القداس الباسيلي', sub: 'للقديس باسيليوس الكبير', parts: [
        ('تقدمة الحمل', 'يرفع الكاهن الحمل ويقول…'),
        ('صلاة الصلح', 'السلام لك يا مذبح الله…'),
      ])));
  testWidgets('search', (t) async => run(
      t,
      'hdr-search.png',
      const V3Search(query: 'النعمة', total: 1, hits: [
        ('مزامير', 23, 1, 'الرب يرعاني فلا يعوزني شيء')
      ])));
}
