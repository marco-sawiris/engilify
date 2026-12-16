import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  const audio = MethodChannel('xyz.luan/audioplayers');
  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(audio, (c) async => null);
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    final d = await File('test/design/NotoNaskhArabic-Regular.ttf').readAsBytes();
    await (FontLoader('Naskh')..addFont(Future.value(ByteData.view(d.buffer)))).load();
    for (final e in {
      'Amiri': ['Amiri-Regular.ttf', 'Amiri-Bold.ttf'],
      'Almarai': ['Almarai-Regular.ttf', 'Almarai-Bold.ttf'],
      'Alexandria': ['Alexandria-300.ttf', 'Alexandria-400.ttf'],
      'ReadexPro': ['ReadexPro-200.ttf', 'ReadexPro-400.ttf'],
    }.entries) {
      final loader = FontLoader(e.key);
      for (final f in e.value) {
        loader.addFont(rootBundle.load('assets/fonts/$f'));
      }
      await loader.load();
    }
    await AppState.init();
    await Bible.load();
  });

  testWidgets('seek hint', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'ph-sanctuary';
    final mat = tracks.firstWhere(
      (t) => t.bookIndex == 39 && t.chapter == 1 && t.audio.startsWith('http'),
      orElse: () => tracks.first,
    );
    debugPrint('TRACK ${mat.id} ${mat.subtitle} ${mat.audio}');
    await tester.runAsync(() async {
      await tester.pumpWidget(host(ReaderScreen(bookIndex: 39, chapter: 1, track: mat)));
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    // زرار «الآية التالية» (skip_next) جوه صف التحكم
    await tester.tap(find.byIcon(Icons.skip_next_rounded).first, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/seek-hint.png'));
  });
}
