import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/reader_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  testWidgets('v3 reader player', (t) async {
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
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: host(V3Reader(
        book: 'إنجيل متى',
        chapter: 1,
        verses: const [
          'كِتَابُ مِيلاَدِ يَسُوعَ الْمَسِيحِ ابْنِ دَاوُدَ ابْنِ إِبْرَاهِيمَ:',
          'إِبْرَاهِيمُ وَلَدَ إِسْحَاقَ. وَإِسْحَاقُ وَلَدَ يَعْقُوبَ. وَيَعْقُوبُ وَلَدَ يَهُوذَا وَإِخْوَتَهُ.',
          'وَيَهُوذَا وَلَدَ فَارِصَ وَزَارَحَ مِنْ ثَامَارَ. وَفَارِصُ وَلَدَ حَصْرُونَ. وَحَصْرُونُ وَلَدَ أَرَامَ.',
          'وَأَرَامُ وَلَدَ عَمِّينَادَابَ. وَعَمِّينَادَابُ وَلَدَ نَحْشُونَ. وَنَحْشُونُ وَلَدَ سَلْمُونَ.',
          'وَسَلْمُونُ وَلَدَ بُوعَزَ مِنْ رَاحَابَ. وَبُوعَزُ وَلَدَ عُوبِيدَ مِنْ رَاعُوثَ. وَعُوبِيدُ وَلَدَ يَسَّى.',
        ],
        chapters: 28,
        playing: true,
        voices: const ['د. عادل نصحي', 'الكتاب المقدس الدرامي', 'الترجمة العربية الجديدة'],
        voice: 'د. عادل نصحي',
        activeVerse: 1,
        progress: 0.44,
        speedLabel: '1.0x',
      ))),
    );
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    for (var i = 0; i < 18; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/v3read.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT v3read.png');
  });
}
