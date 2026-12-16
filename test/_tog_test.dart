import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/widgets.dart';
import 'package:engilify/newui/bible_books.dart';

Future<void> loadFonts() async {
  const fams = {
    'Cairo': ['Cairo-400.ttf', 'Cairo-500.ttf', 'Cairo-600.ttf', 'Cairo-700.ttf', 'Cairo-800.ttf'],
    'Amiri': ['Amiri-Regular.ttf', 'Amiri-Bold.ttf'],
    'Almarai': ['Almarai-Regular.ttf', 'Almarai-Bold.ttf', 'Almarai-ExtraBold.ttf'],
    'Alexandria': ['Alexandria-300.ttf', 'Alexandria-400.ttf', 'Alexandria-500.ttf', 'Alexandria-800.ttf'],
    'ReadexPro': ['ReadexPro-200.ttf', 'ReadexPro-400.ttf', 'ReadexPro-500.ttf', 'ReadexPro-700.ttf'],
  };
  for (final e in fams.entries) {
    final l = FontLoader(e.key);
    for (final f in e.value) {
      l.addFont(Future.value(await rootBundle.load('assets/fonts/$f')));
    }
    await l.load();
  }
  try {
    final p = Platform.environment['HOME'] ?? '/home/sandbox';
    final icons = File('$p/tc/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync();
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  } catch (_) {}
}

Widget host(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Cairo').copyWith(
    scaffoldBackgroundColor: deepNavy,
    colorScheme: const ColorScheme.dark(primary: cyan, secondary: cyan, surface: navy, onSurface: lbni),
    textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Cairo'),
  ),
  builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w ?? const SizedBox()),
  home: KeyedSubtree(key: UniqueKey(), child: child),
);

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
    SharedPreferences.setMockInitialValues({
      'lastBook': 'رومية',
      'lastChapter': 1,
      'readChapters': ['45:1'],
      'recentReads': ['45|1|100'],
    });
    await loadFonts();
    await AppState.init();
    await Bible.load();
    Plans.build();
  });

  Future<void> shot(WidgetTester tester, String name, Widget w) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final t = d.exceptionAsString().split('\n').first;
      if (t.contains('MissingPluginException') || t.contains('UnimplementedError')) return;
      debugPrint('FLERR $name: $t');
    };
    addTearDown(() => FlutterError.onError = prevOnError);
    await tester.runAsync(() async {
      await tester.pumpWidget(host(w));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    for (var i = 0; i < 6; i++) {
      final e = tester.takeException();
      if (e != null) debugPrint('EXC $name: $e');
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/$name.png'));
  }

  testWidgets('bible final', (t) => shot(t, 't-final', const NxBibleBooksScreen()));

  Future<void> shotScrolled(WidgetTester tester, String name, double dy) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final t = d.exceptionAsString().split('\n').first;
      if (t.contains('MissingPluginException') || t.contains('UnimplementedError')) return;
      debugPrint('FLERR $name: $t');
    };
    addTearDown(() => FlutterError.onError = prevOnError);
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const NxBibleBooksScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await tester.runAsync(() async {
      await tester.drag(find.byType(Scrollable).first, Offset(0, -dy));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    for (var i = 0; i < 6; i++) {
      final e = tester.takeException();
      if (e != null) debugPrint('EXC $name: $e');
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/$name.png'));
  }

  testWidgets('bible scrolled 1500', (t) => shotScrolled(t, 't-scroll1', 1500));
  testWidgets('bible scrolled 3000', (t) => shotScrolled(t, 't-scroll2', 3000));
}
