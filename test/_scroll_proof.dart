import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/newui/widgets.dart' show NxPressable;
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/screens/reader_screen.dart';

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
    SharedPreferences.setMockInitialValues({'lastBook': 'متى', 'lastChapter': 1});
    await loadFonts();
    await AppState.init();
    await Bible.load();
  });

  Future<void> shot(WidgetTester tester, Widget w, String name) async {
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
      debugPrint('FLERR $name: $t');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    await tester.runAsync(() async {
      await tester.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 300));

    final pos = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    pos.jumpTo(pos.maxScrollExtent);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    debugPrint('$name: extent=${pos.maxScrollExtent} vp=${pos.viewportDimension} at=${pos.pixels}');
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/$name.png'));
  }

  testWidgets('agpeya last block', (tester) async {
    final m = ContentRegistry.byId('agpeya');
    final e = m.entries.firstWhere((x) => x.id == 'agpeya-terce');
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
      await tester.pumpWidget(host(EntryScreen(entry: e)));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    await tester.pump(const Duration(milliseconds: 300));
    // نفتح آخر جزء في الساعة عشان نشوف آخر بلوك
    final headers = find.byWidgetPredicate(
        (w) => w is NxPressable && w.key != null);
    await tester.tap(headers.at(headers.evaluate().length - 1), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final pos = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    pos.jumpTo(pos.maxScrollExtent);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    debugPrint('agp: extent=${pos.maxScrollExtent} at=${pos.pixels}');
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/scroll-agp.png'));
  });

  testWidgets('bible last verse', (tester) async {
    final i = Bible.indexOfBook('متى');
    await shot(tester, ReaderScreen(bookIndex: i, chapter: 1), 'scroll-bible');
  });
}
