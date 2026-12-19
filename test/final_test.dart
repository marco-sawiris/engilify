import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/widgets.dart' show BgBackdrop;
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
import 'package:engilify/screens/agpeya_screen.dart';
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
      // نفس شل التطبيق: الصورة اللي ورا كل الشاشات (main.dart)، عشان
      // الرندر يبان زي التطبيق الحقيقي والزجاج ياخد اللي وراه.
      builder: (context, c) => Directionality(
        textDirection: TextDirection.rtl,
        child: ValueListenableBuilder<String>(
          valueListenable: AppState.bgId,
          builder: (context, id, __) {
            final bg = AppState.bgById(id);
            final body = c ?? const SizedBox();
            return Stack(fit: StackFit.expand, children: [
              Positioned.fill(
                  child: BgBackdrop(bg: bg, child: const SizedBox.expand())),
              body,
            ]);
          },
        ),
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
  testWidgets('final', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await shoot(tester, 'v-fire', const HomeScreen(), '01-home');
    await shoot(tester, 'v-fire', const BibleScreen(), '02-ot-nt');
    await shoot(tester, 'v-fire', const BookListScreen(ot: false), '03-books');
    await shoot(tester, 'v-fire', const ReaderPageScreen(bookIndex: 40), '04-reader-choose');
    await shoot(tester, 'v-fire', ChaptersScreen(bookIndex: 40), '05-chapters');
    await shoot(tester, 'v-fire', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2), '06-reader-dark');
    await sheet(tester, 'v-fire', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2), Icons.text_fields, '07-font-tashkeel');
    await sheet(tester, 'v-fire', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2), Icons.tune, '65-bg-videos');
    await sheet(tester, 'ph-clouds', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2), Icons.tune, '66-bg-images');
    AppState.tashkeel.value = false;
    await shoot(tester, 'v-fire', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2), '08-reader-no-tashkeel');
    AppState.tashkeel.value = true;
    await shoot(tester, 'ph-clouds', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2), '09-reader-light');
    await shoot(tester, 'v-fire', const MangaliaScreen(), '10-mangalia');
    await shoot(tester, 'v-fire', const AgpeyaScreen(), '11-agpeya');
    await shoot(tester, 'v-fire', const ReaderChoiceScreen(ot: false), '20-choose-reader');
    await shoot(tester, 'v-fire', const BookListScreen(ot: false, reader: kReaderBarsoum), '21-books-barsoum');
    await shoot(tester, 'v-fire', const BookListScreen(ot: true, reader: kReaderBarsoum), '22-books-barsoum-ot');
    await shoot(tester, 'v-fire', const BookListScreen(ot: true, reader: kReaderAdel), '23-books-adel-ot');
    await shoot(tester, 'v-fire', const HomeScreen(), '24-home-sea');
  });
}
