import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/liturgical_day.dart';
import 'package:engilify/screens/psalmody_screen.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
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

  testWidgets('psalmody days', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') || x.contains('Timer is still pending')) return;
      debugPrint('FLERR days: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    final mod = ContentRegistry.byId('psalmody');
    final todayId = psalmodyDayId(liturgicalToday());
    var days = const <PsalmodyDay>[];
    await tester.runAsync(() async {
      days = await buildPsalmodyDays('psalmody');
    });
    AppState.bgId.value = 'c-navy';
    await tester.runAsync(() async {
      await tester.pumpWidget(host(PsalmodyDaysScreen(module: mod, days: days, todayId: todayId)));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/days-picker.png'));

    await tester.tap(find.text('السبت').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/days-sat.png'));
  });
}
