import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/content/heroes_content.dart';
import 'package:engilify/newui/v3/heroes_v3.dart';
import 'package:engilify/newui/v3/player_bar_v3.dart' show V3PlayerBar, V3MiniPlayerBar;
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

Future<void> run(WidgetTester t, {required bool collapsed, required String name}) async {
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
  FlutterError.onError = (d) => print('WIDGET-ERROR: ${d.exception}');

  late List<HeroEpisode> eps;
  await t.runAsync(() async {
    await loadFonts();
    await AppState.init();
    eps = await HeroesContent.load('heroines');
  });
  final ep = eps.firstWhere((e) => e.title.trim() == 'حواء');
  final key = GlobalKey();
  await t.pumpWidget(RepaintBoundary(
      key: key, child: host(V3HeroStoryPage(episode: ep, debugCollapsed: collapsed))));
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
  await t.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 1300));
  });
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
  double? stripBottom0;
  for (final e in find.byType(Scrollable).evaluate()) {
    final st = (e as StatefulElement).state as ScrollableState;
    if (st.position.axis == Axis.horizontal) {
      final b = e.renderObject as RenderBox;
      stripBottom0 = b.localToGlobal(Offset.zero).dy + b.size.height;
    }
  }
  double? firstLine0;
  for (final e in find.byType(RichText).evaluate()) {
    final rp = e.renderObject;
    if (rp is! RenderParagraph) continue;
    final plain = rp.text.toPlainText();
    if (plain.length < 40) continue;
    final boxes = rp.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: plain.length));
    if (boxes.isEmpty) continue;
    final origin = rp.localToGlobal(Offset.zero);
    final top = origin.dy + boxes.first.top;
    if (firstLine0 == null || top < firstLine0) firstLine0 = top;
  }
  if (stripBottom0 != null && firstLine0 != null) {
    print('GAPTOP ${(firstLine0 - stripBottom0).toStringAsFixed(1)} '
        '(strip=$stripBottom0 first=$firstLine0)');
  }
  // انزل لآخر القايمة (بعد ما نقيس الجاب العلوي)
  final sc = find.byType(Scrollable);
  for (final e in sc.evaluate()) {
    final st = (e as StatefulElement).state as ScrollableState;
    if (st.position.axis == Axis.vertical) {
      st.position.jumpTo(st.position.maxScrollExtent);
    }
  }
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
  // قياس: حد المشغل العلوي وآخر سطر مرسوم
  double? playerTop;
  for (final e in find.byType(V3PlayerBar).evaluate()) {
    final b = e.renderObject as RenderBox;
    playerTop = b.localToGlobal(Offset.zero).dy;
  }
  for (final e in find.byType(ClipRRect).evaluate()) {
    // تجاهل
  }
  double? lastLineBottom;
  double? lastLineTop;
  for (final e in find.byType(RichText).evaluate()) {
    final rp = e.renderObject;
    if (rp is! RenderParagraph) continue;
    final plain = rp.text.toPlainText();
    if (plain.length < 40) continue;
    final boxes = rp.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: plain.length));
    if (boxes.isEmpty) continue;
    final origin = rp.localToGlobal(Offset.zero);
    for (final b in boxes) {
      final top = origin.dy + b.top;
      final bot = origin.dy + b.bottom;
      if (lastLineBottom == null || bot > lastLineBottom) {
        lastLineBottom = bot;
        lastLineTop = top;
      }
    }
  }
  // حد شريط الحكايات من تحت + أول سطر من فوق
  double? stripBottom;
  for (final e in find.byType(Scrollable).evaluate()) {
    final st = (e as StatefulElement).state as ScrollableState;
    if (st.position.axis == Axis.horizontal) {
      final b = e.renderObject as RenderBox;
      stripBottom = b.localToGlobal(Offset.zero).dy + b.size.height;
    }
  }
  double? firstLineTop;
  for (final e in find.byType(RichText).evaluate()) {
    final rp = e.renderObject;
    if (rp is! RenderParagraph) continue;
    final plain = rp.text.toPlainText();
    if (plain.length < 40) continue;
    final boxes = rp.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: plain.length));
    if (boxes.isEmpty) continue;
    final origin = rp.localToGlobal(Offset.zero);
    final top = origin.dy + boxes.first.top;
    if (firstLineTop == null || top < firstLineTop) firstLineTop = top;
  }
  print('MEASURE $name stripBottom=$stripBottom firstLineTop=$firstLineTop '
      'playerTop=$playerTop lastLineBottom=$lastLineBottom');
  if (stripBottom != null && firstLineTop != null) {
    print('GAP top=${(firstLineTop - stripBottom).toStringAsFixed(1)}');
  }
  if (playerTop != null && lastLineBottom != null) {
    print('GAP bottom=${(playerTop - lastLineBottom).toStringAsFixed(1)}');
  }
  final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final img = await boundary.toImage(pixelRatio: 3.0);
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
  print('SHOT $name ok');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('gap open', (t) async {
    await run(t, collapsed: false, name: 'hero_gap_open');
  });
}
