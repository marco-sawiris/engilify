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
  const audio = MethodChannel('xyz.luan/audioplayers');
  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(audio, (c) async => null);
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

  testWidgets('hub demo', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') ||
          x.contains('UnimplementedError') ||
          x.contains('Unable to load asset') ||
          x.contains('Timer is still pending')) return;
      debugPrint('FLERR hub: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    Future<void> shot(int section, String n) async {
      AppState.bgId.value = 'c-navy';
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(NxHubScreen(section: section)));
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
        ]) {
          await precacheImage(AssetImage(a), ctx);
        }
        await Future<void>.delayed(const Duration(milliseconds: 800));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('full/hub-$n.png'),
      );
    }

    await shot(0, 'bible');
    await shot(1, 'agpeya');
  });
}
