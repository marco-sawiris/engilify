import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/widgets/bg_picker.dart';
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

  testWidgets('new photo backgrounds', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') ||
          x.contains('Unable to load asset')) return;
      debugPrint('FLERR bg: $x');
    };
    addTearDown(() => FlutterError.onError = prev);

    // لوحة الصور بعد الإضافة
    AppState.bgId.value = 'ph-sea-calm';
    await tester.runAsync(() async {
      await tester.pumpWidget(host(Scaffold(
        backgroundColor: const Color(0xFF04122A),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: BgPicker(videos: false, onPick: () {}),
          ),
        ),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/bg-panel.png'));

    // ٣ خلفيات مختلفة + نص القراءة
    for (final id in ['ph-dawn', 'ph-waves', 'ph-stars']) {
      AppState.bgId.value = id;
      await tester.runAsync(() async {
        await tester.pumpWidget(host(ReaderScreen(bookIndex: 42, chapter: 1, track: tracks.first)));
        await Future<void>.delayed(const Duration(milliseconds: 1200));
      });
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/bg-read-$id.png'));
      await tester.pumpWidget(const SizedBox());
    }
  });
}
