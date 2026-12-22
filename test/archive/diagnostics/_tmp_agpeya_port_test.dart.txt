import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/agpeya_player.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/hosted_audio.dart';
import 'package:engilify/offline.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/screens/agpeya_screen.dart';

import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const audio = MethodChannel('xyz.luan/audioplayers');
  const audioEvents = MethodChannel('xyz.luan/audioplayers/events');
  const audioGlobal = MethodChannel('xyz.luan/audioplayers.global');
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(audio, (call) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(audioEvents, (call) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(audioGlobal, (call) async => null);
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
    Plans.build();
  });

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    String? query,
    double scroll = 0,
    String? tapReader,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.bgId.value = 'c-navy';
    AppState.baseBgId = 'c-navy';
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(const AgpeyaScreen()));
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(AgpeyaScreen));
      for (final a in const [
        'assets/img/ap_prime.jpg',
        'assets/img/ap_terce.jpg',
        'assets/img/ap_sext.jpg',
        'assets/img/ap_none.jpg',
        'assets/img/ap_vespers.jpg',
        'assets/img/ap_compline.jpg',
        'assets/img/ap_veil.jpg',
        'assets/img/ap_midnight.jpg',
        'assets/img/ap_midnight2.jpg',
        'assets/img/ap_midnight3.jpg',
        'assets/img/reader_barsoum.jpg',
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
    if (tapReader != null) {
      await tester.tap(find.text(tapReader).first);
      await tester.pump(const Duration(milliseconds: 300));
    }
    if (query != null) {
      await tester.enterText(find.byType(TextField), query);
    }
    if (scroll > 0) {
      await tester.drag(find.byType(ListView).first, Offset(0, -scroll));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pump(const Duration(milliseconds: 400));
    final err = tester.takeException();
    if (err != null) debugPrint('SCREEN FAIL $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agpeyaport/$name.png'));
  }

  testWidgets('default', (t) => shoot(t, 'default'));

  testWidgets('reader-boles', (t) => shoot(t, 'reader-boles', tapReader: 'بولس ملاك', scroll: 60));

  testWidgets('bottom-boles', (t) => shoot(t, 'bottom-boles', tapReader: 'بولس ملاك', scroll: 1800));

  testWidgets('hint-adel', (t) => shoot(t, 'hint-adel', tapReader: 'عادل ماهر', scroll: 90));

  testWidgets('playing', (t) async {
    AgpeyaPlayer.instance.url.value = '${kAgpeyaBase}boles/02.opus';
    AgpeyaPlayer.instance.title.value = 'صلاة باكر';
    AgpeyaPlayer.instance.playing.value = true;
    await shoot(t, 'playing', tapReader: 'بولس ملاك', scroll: 330);
    AgpeyaPlayer.instance.url.value = null;
    AgpeyaPlayer.instance.playing.value = false;
  });

  testWidgets('download', (t) async {
    OfflineStore.progressOf('${kAgpeyaBase}boles/01.opus').value = 0.42;
    await shoot(t, 'download', tapReader: 'بولس ملاك', scroll: 1800);
  });
}
