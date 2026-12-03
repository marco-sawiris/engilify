import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/screens/home_screen.dart';
import 'package:engilify/screens/setup_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/about_screen.dart';
import 'package:engilify/screens/search_screen.dart';
import 'package:engilify/screens/bookmarks_screen.dart';
import 'package:engilify/screens/placeholders.dart';
import 'package:engilify/screens/mangalia_screen.dart';
import 'package:engilify/screens/plan_screen.dart';
import 'package:engilify/screens/progress_screen.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/verse_card.dart';
import 'support/plugin_mocks.dart';

Future<void> loadCairo() async {
  for (final w in [400, 500, 600, 700, 800]) {
    final data = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    final loader = FontLoader('Cairo')..addFont(Future.value(data));
    await loader.load();
  }
  try {
    final icons = File('/home/sandbox/toolchain/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
        .readAsBytesSync();
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  } catch (_) {}
}

Widget host(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: deepNavy,
        colorScheme: const ColorScheme.dark(primary: gold),
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Cairo'),
      ),
      builder: (context, c) => Directionality(
        textDirection: TextDirection.rtl,
        child: c ?? const SizedBox(),
      ),
      home: KeyedSubtree(key: UniqueKey(), child: child),
    );

Future<void> shoot(WidgetTester tester, String bg, Widget screen, String name) async {
  AppState.bgId.value = bg;
  await tester.pumpWidget(const SizedBox());
  await tester.runAsync(() async {
    await tester.pumpWidget(host(screen));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
  });
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  tester.takeException();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('final/$name.png'));
}

Future<void> sheet(WidgetTester tester, String bg, Widget screen, IconData icon, String name) async {
  AppState.bgId.value = bg;
  await tester.pumpWidget(const SizedBox());
  await tester.runAsync(() async {
    await tester.pumpWidget(host(screen));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
  });
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byIcon(icon));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  tester.takeException();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('final/$name.png'));
}

void main() {
  setUpAll(() async {
    installAudioVideoMocks();
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('sizes', (tester) async {
    for (final sz in [const Size(360, 640), const Size(412, 915)]) {
      tester.view.physicalSize = sz * 2;
      tester.view.devicePixelRatio = 2;
      final tag = '${sz.width.toInt()}';
      await shoot(tester, 'v-fire', const HomeScreen(), '50-home-$tag');
      await shoot(tester, 'v-fire', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2), '51-player-$tag');
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('player', (tester) async {
    final r = ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2);
    await shoot(tester, 'v-fire', const HomeScreen(), '40-home');
    await shoot(tester, 'v-fire', r, '30-player');
    AppState.bgId.value = 'v-fire';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(r));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byIcon(Icons.spa_outlined).last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('final/31-player-ambient.png'));
    await sheet(tester, 'v-fire', r, Icons.nightlight_outlined, '32-player-sleep');
  });

}
