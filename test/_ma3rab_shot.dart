// القارئ الحقيقي (V3AgpeyaReadPage) بأحد الشعانين — عمودين عربي/معرّب (٢٦/١٢).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/local_content.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ma3rab-reader', (t) async {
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

    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      final secs = await LocalContent.sections('psalmody', 'ps-55');
      print('SECS ${secs?.length}');
      final s1 = secs![2];
      print('SEC1 "${s1.title}" paras=${s1.paragraphs.length} ma3rab=${s1.ma3rab?.length} nonEmptyMa=${s1.ma3rab?.where((x) => x.trim().isNotEmpty).length}');
    });

    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(const V3AgpeyaReadPage(
          entryId: 'ps-55',
          title: 'سبت الفرح',
          moduleId: 'psalmody',
          startSection: 2,
        ))));
    for (var i = 0; i < 16; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1600));
    });
    for (var i = 0; i < 16; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 3.0);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    File('test/shots/ma3rab-reader.png')
        .writeAsBytesSync(bd!.buffer.asUint8List());
    print('SHOT ma3rab-reader ok');
  });
}
