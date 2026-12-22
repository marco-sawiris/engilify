import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/newui/bible_books.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/reader_screen.dart' show ReaderCircle;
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

  void quiet(WidgetTester tester, String tag) {
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') ||
          x.contains('UnimplementedError') ||
          x.contains('Unable to load asset') ||
          x.contains('Timer is still pending')) return;
      debugPrint('FLERR $tag: $x');
    };
    addTearDown(() => FlutterError.onError = prev);
  }

  testWidgets('bible view modes', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    quiet(tester, 'bible');
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const NxBibleBooksScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    for (final mode in ['list', 'compact', 'grid', 'squares']) {
      AppState.booksLayout.value = mode;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      tester.takeException();
      debugPrint('MODE $mode');
      await expectLater(
          find.byType(MaterialApp), matchesGoldenFile('full/vm-$mode.png'));
    }
  });

  testWidgets('reader chapter nav below player', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    quiet(tester, 'reader');
    AppState.bgId.value = 'ph-sanctuary';
    await tester.runAsync(() async {
      await tester.pumpWidget(host(ReaderScreen(bookIndex: 42, chapter: 1, track: tracks.first)));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/nav-below.png'));
  });

  testWidgets('agpeya narrator drag', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    quiet(tester, 'agpeya');
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const AgpeyaScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/agp-before.png'));

    // سحب شمال (زي ما الإصبع بيلف الصف) بمقدار خطوتين.
    final c = tester.getCenter(find.byType(ReaderCircle).first);
    await tester.dragFrom(c, const Offset(-140, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/agp-after.png'));
  });
}
