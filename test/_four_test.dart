import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/bible_books.dart';
import 'package:engilify/screens/bible_screen.dart' show bookHeaderAsset;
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

  testWidgets('four ways', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') || x.contains('Unable to load asset') || x.contains('Timer is still pending')) return;
      debugPrint('FLERR four: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    Future<void> shot(String layout, String names, String n) async {
      AppState.booksLayout.value = layout;
      AppState.bookNameStyle.value = names;
      AppState.bgId.value = 'c-navy';
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(const NxBibleBooksScreen(ot: true)));
        final ctx = tester.element(find.byType(NxBibleBooksScreen));
        for (final b in Bible.books) {
          final a = bookHeaderAsset(b.name);
          if (a != null) await precacheImage(AssetImage(a), ctx);
        }
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      });
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/four-$n.png'));
    }

    await shot('grid', 'full', 'grid-full');
    await shot('grid', 'short', 'grid-short');
    await shot('list', 'full', 'list-full');
    await shot('list', 'short', 'list-short');
  });
}
