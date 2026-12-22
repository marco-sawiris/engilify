import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/hub.dart';
import 'package:engilify/newui/widgets.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({'lastBook': 'متى', 'lastChapter': 12});
    await loadCairo();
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

  for (final c in [
    ('flat', 'c-navy', 0.0),
    ('glow', 'v-appglow', 1.0),
    ('glow16', 'v-appglow', 1.6),
    ('candles', 'ph-candles', 0.0),
  ]) {
    testWidgets('hub glass ${c.$1}', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      FlutterError.onError = (d) {
        final x = d.exceptionAsString().split('\n').first;
        if (x.contains('MissingPluginException') || x.contains('UnimplementedError') || x.contains('Unable to load asset') || x.contains('Timer is still pending')) return;
        debugPrint('FLERR: $x');
      };
      AppState.bgId.value = c.$2;
      nxBackdropFrame = c.$3 == 0
          ? null
          : NxVideoFrame(asset: 'assets/bg/appglow-frame.jpg', zoom: c.$3);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(NxHubScreen(section: 0)));
        final ctx = tester.element(find.byType(NxHubScreen));
        for (final a in const [
          'assets/headers/hdr_matthew.webp',
          'assets/img/reader_barsoum.jpg',
          'assets/img/nasshi.jpg',
          'assets/img/reader_drama.png',
          'assets/img/reader_onav.jpg',
          'assets/icons/scroll_ot.png',
          'assets/img/reader_boles.jpg',
          'assets/img/reader_adel.jpg',
          'assets/img/reader_abofam.jpg',
          'assets/img/reader_gergis.jpg',
          'assets/img/reader_sater.jpg',
          'assets/bg/ph-deesis.jpg',
          'assets/bg/ph-candles.jpg',
          'assets/bg/appglow-frame.jpg',
        ]) {
          await precacheImage(AssetImage(a), ctx);
        }
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/hub-glass-${c.$1}.png'));
    });
  }
}
