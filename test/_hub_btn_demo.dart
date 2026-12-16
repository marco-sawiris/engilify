import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/hub.dart';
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
    ('btn-bible', 0, 0.0),
    ('btn-bible-s130', 0, -130.0),
    ('btn-bible-s170', 0, -170.0),
    ('btn-agpeya', 1, 0.0),
    ('btn-agpeya-s200', 1, -200.0),
  ]) {
    testWidgets('hub ${c.$1}', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      FlutterError.onError = (d) {
        final x = d.exceptionAsString().split('\n').first;
        if (x.contains('MissingPluginException') ||
            x.contains('UnimplementedError') ||
            x.contains('Unable to load asset') ||
            x.contains('Timer is still pending')) return;
        debugPrint('FLERR: $x');
      };
      AppState.bgId.value = 'c-navy';
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(NxHubScreen(section: c.$2)));
        final ctx = tester.element(find.byType(NxHubScreen));
        for (final a in const [
          'assets/headers/hdr_matthew.webp',
          'assets/icons/scroll_ot.png',
          'assets/img/reader_boles.jpg',
          'assets/img/reader_adel.jpg',
          'assets/img/reader_barsoum.jpg',
          'assets/img/reader_gergis.jpg',
          'assets/img/reader_sater.jpg',
          'assets/img/nasshi.jpg',
          'assets/img/reader_onav.jpg',
          'assets/img/reader_drama.png',
          'assets/img/reader_abofam.jpg',
        ]) {
          await precacheImage(AssetImage(a), ctx);
        }
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      if (c.$3 != 0) {
        final st = tester.state<ScrollableState>(find.byType(Scrollable).last);
        st.position.jumpTo(-c.$3);
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/hub-${c.$1}.png'));
    });
  }
}
