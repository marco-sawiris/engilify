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
import 'package:engilify/newui/v3/v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

void main() {
  Future<void> run(WidgetTester t, String name, int mode, double prog) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({'sync_hl': mode});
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
    final verses = [
      'طُوبَى لِلْمَسَاكِينِ بِالرُّوحِ، لِأَنَّ لَهُمْ مَلَكُوتَ السَّمَاوَاتِ.',
      'طُوبَى لِلْجِيَاعِ إِلَى الْبِرِّ، لِأَنَّهُمْ يُشْبَعُونَ.',
      'طُوبَى لِلرُّحَمَاءِ، لِأَنَّهُمْ يَرْحَمُونَ. طُوبَى لِلْأَنْقِيَاءِ الْقَلْبِ، لِأَنَّهُمْ يُعَايِنُونَ اللهَ.',
      'طُوبَى لِصَانِعِي السَّلَامِ، لِأَنَّهُمْ أَبْنَاءَ اللهِ يُدْعَوْنَ.',
    ];
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: host(V3Reader(
          book: 'متى',
          chapter: 5,
          verses: verses,
          activeVerse: 2,
          verseProgress: prog,
        ))));
    for (var i = 0; i < 26; i++) { await t.pump(const Duration(milliseconds: 90)); }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    print('SHOT $name mode=$mode prog=$prog');
  }

  testWidgets('hl-word', (t) async => run(t, 'hl-word.png', 2, 0.55));
  testWidgets('hl-line', (t) async => run(t, 'hl-line.png', 1, 0.55));
}
