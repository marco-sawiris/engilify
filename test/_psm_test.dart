import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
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

  testWidgets('psalmody naqus', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') || x.contains('Unable to load asset')) return;
      debugPrint('FLERR psm: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    final mod = ContentRegistry.byId('psalmody');
    final entry = mod.entries.firstWhere((e) => e.id == 'ps-01');

    Future<void> shot(int idx, String n) async {
      AppState.bgId.value = 'c-navy';
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(PsalmodyEntryScreen(entry: entry, initialIndex: idx)));
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/$n.png'));
    }

    await shot(7, 'psm01-7');
    await shot(0, 'psm01-0');
    final kiahk = mod.entries.firstWhere((e) => e.id == 'ps-10');
    AppState.bgId.value = 'c-navy';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(PsalmodyEntryScreen(entry: kiahk, initialIndex: 1)));
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/psm10-1.png'));
    final noMa = mod.entries.firstWhere((e) => e.id == 'ps-13');
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(PsalmodyEntryScreen(entry: noMa, initialIndex: 0)));
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/psm13-0.png'));
  });
}
