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

  testWidgets('view toggles', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') ||
          x.contains('Unable to load asset') || x.contains('Timer is still pending')) return;
      debugPrint('FLERR vt: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    Future<void> settle() async {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 700));
      });
      await tester.pump(const Duration(milliseconds: 250));
      tester.takeException();
    }

    await tester.runAsync(() async {
      await tester.pumpWidget(host(const NxBibleBooksScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    debugPrint('STATE start layout=${AppState.booksLayout.value} name=${AppState.bookNameStyle.value} density=${NxBibleBooksScreen.density}');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/vt-0-start.png'));

    Future<void> tapIcon(IconData icon, String tag) async {
      final f = find.byIcon(icon);
      debugPrint('FOUND $tag -> ${f.evaluate().length}');
      if (f.evaluate().isEmpty) return;
      await tester.tap(f.first, warnIfMissed: false);
      await tester.pump();
      await settle();
      debugPrint('STATE after $tag: layout=${AppState.booksLayout.value} name=${AppState.bookNameStyle.value}');
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/vt-$tag.png'));
    }

    await tapIcon(Icons.grid_view_rounded, '1-grid');
    await tapIcon(Icons.short_text, '2-short');
    await tapIcon(Icons.view_list_rounded, '3-list');
    await tapIcon(Icons.subject, '4-full');
  });
}
