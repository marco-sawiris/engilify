import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/agpeya_screen.dart';

import '_agp_test.dart' show loadFonts, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const audio = MethodChannel('xyz.luan/audioplayers');
  const audioEvents = MethodChannel('xyz.luan/audioplayers/events');
  const audioGlobal = MethodChannel('xyz.luan/audioplayers.global');
  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(audio, (c) async => null);
    m.setMockMethodCallHandler(audioEvents, (c) async => null);
    m.setMockMethodCallHandler(audioGlobal, (c) async => null);
    SharedPreferences.setMockInitialValues({'lastBook': 'متى', 'lastChapter': 12});
    await loadFonts();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('agpeya screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final t = d.exceptionAsString().split('\n').first;
      if (t.contains('MissingPluginException') ||
          t.contains('UnimplementedError') ||
          t.contains('Unable to load asset') ||
          t.contains('Timer is still pending')) return;
      debugPrint('FLERR agp: $t');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    await tester.runAsync(() async {
      await tester.pumpWidget(host(const AgpeyaScreen()));
      final ctx = tester.element(find.byType(AgpeyaScreen));
      for (final a in const [
        'assets/img/reader_barsoum.jpg',
        'assets/img/reader_boles.jpg',
        'assets/img/reader_adel.jpg',
        'assets/img/reader_abofam.jpg',
        'assets/img/reader_gergis.jpg',
        'assets/img/reader_sater.jpg',
      ]) {
        await precacheImage(AssetImage(a), ctx);
      }
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/agp-screen.png'));
  });
}
