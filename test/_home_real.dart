import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/home.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const audio = MethodChannel('xyz.luan/audioplayers');
  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(audio, (c) async => null);
    SharedPreferences.setMockInitialValues({
      'lastBook': 'يوحنا',
      'lastChapter': 3,
      'readChapters': ['42:1', '42:2', '42:3', '43:1', '43:2', '43:3'],
      'bookmarks': ['يوحنا:3:16', 'رومية:8:28'],
    });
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

  testWidgets('real home', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') || x.contains('Unable to load asset') || x.contains('Timer is still pending')) return;
      debugPrint('FLERR home: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    await tester.runAsync(() async {
      await tester.pumpWidget(host(const NxHomeScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/home-real.png'));

    // نفس الشاشة مسحوبة لتحت: باقي الأقسام.
    final st = tester.state<ScrollableState>(find.byType(Scrollable).first);
    st.position.jumpTo(st.position.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/home-real-end.png'));
  });
}
