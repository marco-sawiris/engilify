import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/bible_books.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const audio = MethodChannel('xyz.luan/audioplayers');
  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(audio, (c) async => null);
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

  testWidgets('four view modes', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') ||
          x.contains('Unable to load asset') || x.contains('Timer is still pending')) return;
      debugPrint('FLERR vm: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    Future<void> mount() async {
      await tester.runAsync(() async {
        await tester.pumpWidget(host(const NxBibleBooksScreen()));
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      });
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
    }

    for (final mode in ['list', 'compact', 'grid', 'squares']) {
      AppState.booksLayout.value = mode;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      tester.takeException();
      final prefs = await SharedPreferences.getInstance();
      debugPrint('MODE $mode | notifier=${AppState.booksLayout.value} | prefs=${prefs.getString('books_layout')}');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/vm-$mode.png'));
      // الضغط على زر الوضع من الشاشة نفسها (اختبار الـonTap الحقيقي)
      await tester.tap(find.byIcon(_iconFor(mode)).first, warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final p2 = await SharedPreferences.getInstance();
      debugPrint('  after tap -> notifier=${AppState.booksLayout.value} prefs=${p2.getString('books_layout')}');
      tester.takeException();
    }

    // استمرارية بعد «إعادة تشغيل»: نحفظ وضع، نصفر الحالة، ونعمل init تاني.
    AppState.setBooksLayout('squares');
    AppState.booksLayout.value = 'list';
    await AppState.init();
    debugPrint('PERSIST after re-init -> ${AppState.booksLayout.value}');
    AppState.setBookNameStyle('short');
    AppState.bookNameStyle.value = 'full';
    await AppState.init();
    debugPrint('PERSIST name after re-init -> ${AppState.bookNameStyle.value}');
    AppState.setBooksLayout('list');
    AppState.setBookNameStyle('full');
  });
}

IconData _iconFor(String mode) => switch (mode) {
  'compact' => Icons.view_headline_rounded,
  'grid' => Icons.grid_view_rounded,
  'squares' => Icons.apps_rounded,
  _ => Icons.view_list_rounded,
};
