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
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
}

void main() {
  setUpAll(() async {
    installAudioVideoMocks();
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('renders', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    await shoot(tester, 'v-fire', const HomeScreen(), '01-home-fire');
    await shoot(tester, 'v-fire', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2), '03b-reader-fire');
    await shoot(tester, 'ph-candles', const HomeScreen(), '01-home-candles');
    await shoot(tester, 'ph-sanctuary', const HomeScreen(), '01b-home-sanctuary');
    await shoot(tester, 'v-glow', const HomeScreen(), '01c-home-glow');
    await shoot(tester, 'v-valley', const HomeScreen(), '01d-home-valley');
    await shoot(tester, 'ph-candles', SetupScreen(track: tracks.first), '02-setup-candles');
    await shoot(tester, 'ph-night', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first), '03-reader-night');
    await shoot(tester, 'ph-candles', ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first), '04-reader-candles');
    await shoot(
        tester,
        'ph-night',
        ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2),
        '04b-reader-highlight');
    await shoot(tester, 'c-navy', const BibleScreen(), '05-bible-navy');
    await shoot(tester, 'c-navy', const BookListScreen(ot: false), '05b-books-nt');
    await shoot(tester, 'ph-sanctuary', const ReaderPageScreen(bookIndex: 40), '05c-reader-page');
    await shoot(tester, 'c-navy', const ReaderPageScreen(bookIndex: 19), '05d-reader-page-noaudio');
    await shoot(tester, 'c-navy', const AboutScreen(), '06-about');
    await shoot(tester, 'ph-sanctuary', ChaptersScreen(bookIndex: 40), '07-chapters');
    await shoot(tester, 'ph-sanctuary', const SearchScreen(), '08-search');
    await shoot(tester, 'ph-sanctuary', const BookmarksScreen(), '09-bookmarks');
    // شاشة القراءة وبوكس الصوت المحيط والخلفية مفتوح
    AppState.bgId.value = 'ph-night';
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first)));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/04c-reader-ambient-sheet.png'));

    await shoot(tester, 'c-navy', const AgpeyaScreen(), '10-agpeya');
    await shoot(tester, 'c-navy', const KatamerosScreen(), '11-katameros');
    await shoot(tester, 'c-navy', const KhulagyScreen(), '12-khulagy');
    await shoot(tester, 'ph-candles', const MangaliaScreen(), '13-mangalia');
    await shoot(tester, 'c-navy', const MangaliaScreen(), '13b-mangalia-navy');

    // بيانات تجريبية للتقدم عشان الرندر يبان فيه أرقام
    for (var c = 1; c <= 12; c++) {
      AppState.markRead(39, c);
    }
    for (var c = 1; c <= 5; c++) {
      AppState.markRead(40, c);
    }
    for (var c = 1; c <= 3; c++) {
      AppState.markRead(0, c);
    }
    // كتب إضافية عشان شاشة التقدم تبان ممتلئة في الرندر
    for (var b = 1; b <= 10; b++) {
      final n = b == 1 ? 50 : (b <= 4 ? 24 : 21);
      for (var c = 1; c <= n; c++) {
        AppState.markRead(b, c);
      }
    }
    for (var d = 1; d <= 17; d++) {
      AppState.planDone.add('gospels:$d');
    }
    Plans.build();

    await shoot(tester, 'ph-candles', const PlanScreen(), '14-plan');
    await shoot(tester, 'ph-candles', PlanDetailScreen(plan: Plans.all.first), '15-plan-detail');
    await shoot(tester, 'c-navy', const ProgressScreen(), '16-progress');
    await shoot(
        tester,
        'c-navy',
        const Material(
          color: Color(0xFF05070F),
          child: Center(
            child: VerseCard(
            bookName: 'إنجيل يوحنا',
            chapter: 3,
            verse: 16,
              text: 'لأَنَّهُ هَكَذَا أَحَبَّ ٱللهُ ٱلْعَالَمَ حَتَّى بَذَلَ ٱبْنَهُ ٱلْوَحِيدَ، '
                  'لِكَيْ لَا يَهْلِكَ كُلُّ مَنْ يُؤْمِنُ بِهِ، بَلْ تَكُونُ لَهُ ٱلْحَيَاةُ ٱلْأَبَدِيَّةُ.',
            ),
          ),
        ),
        '17-verse-card');
  });
}
