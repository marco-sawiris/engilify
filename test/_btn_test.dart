import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/screens/setup_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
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

  testWidgets('buttons', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') || x.contains('Unable to load asset')) return;
      debugPrint('FLERR btn: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    Future<void> shot(Widget w, String n) async {
      AppState.bgId.value = 'c-navy';
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(w));
        await Future<void>.delayed(const Duration(milliseconds: 1200));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/$n.png'));
    }

    await shot(const SetupScreen(), 'btn-setup');
    await shot(ReaderScreen(bookIndex: 42, chapter: 1, track: tracks.first), 'btn-reader');
    final st = tester.state<ScrollableState>(find.byType(Scrollable).first);
    for (var i = 0; i < 6; i++) {
      st.position.jumpTo(st.position.maxScrollExtent);
      await tester.pump(const Duration(milliseconds: 120));
      tester.takeException();
    }
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/btn-reader-end.png'));
  });
}
