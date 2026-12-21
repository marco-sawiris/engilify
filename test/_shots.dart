import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/highlights.dart';
import 'package:engilify/reading_plan.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/content/liturgy_content.dart';
import 'package:engilify/content/local_content.dart';
import 'package:engilify/newui/sheets.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/liturgy_read_v3.dart';
import 'package:engilify/newui/v3/search_page_v3.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/font_sheet_v3.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
import 'package:engilify/newui/v3/reader_tools_v3.dart' show showV3AmbientSheet;
import 'package:engilify/newui/v3/setup_page_v3.dart';
import 'package:engilify/screens/module_screen.dart' show showAgpeyaReaderSheet;
import 'package:engilify/screens/splash_screen.dart';
import 'final_test.dart' show host;

Future<void> loadFonts() async {
  // خط أيقونات Font Awesome (الحمامة) — لازم يتحمّل في الاختبارات وإلا
  // الأيقونة تطلع مربع فاضي.
  try {
    final fa = await rootBundle.load(
        'packages/font_awesome_flutter/lib/fonts/Font-Awesome-7-Free-Solid-900.otf');
    await (FontLoader('FontAwesomeSolid')..addFont(Future.value(fa))).load();
    // FaIconData بيحمل fontPackage، فالعيلة بتنادى باسم مبدوء بالباكدج.
    await (FontLoader('packages/font_awesome_flutter/FontAwesomeSolid')
          ..addFont(Future.value(fa)))
        .load();
  } catch (e) {
    print('FA-FONT-FAILED: $e');
  }
  for (final w in [400, 500, 600, 700, 800]) {
    final d = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    await (FontLoader('Cairo')..addFont(Future.value(d))).load();
  }
  final n = await rootBundle.load('assets/fonts/NotoNaskhArabic.ttf');
  await (FontLoader('Naskh')..addFont(Future.value(n))).load();
  const fams = <String, List<(int, String)>>{
    'Amiri': [(400, 'Amiri-Regular'), (700, 'Amiri-Bold')],
    'Almarai': [
      (400, 'Almarai-Regular'),
      (700, 'Almarai-Bold'),
      (800, 'Almarai-ExtraBold'),
    ],
    'Alexandria': [
      (300, 'Alexandria-300'),
      (400, 'Alexandria-400'),
      (500, 'Alexandria-500'),
      (800, 'Alexandria-800'),
    ],
    'ReadexPro': [
      (200, 'ReadexPro-200'),
      (400, 'ReadexPro-400'),
      (500, 'ReadexPro-500'),
      (700, 'ReadexPro-700'),
    ],
  };
  for (final e in fams.entries) {
    final loader = FontLoader(e.key);
    for (final f in e.value) {
      final d = await rootBundle.load('assets/fonts/${f.$2}.ttf');
      loader.addFont(Future.value(d));
    }
    await loader.load();
  }
  // أيقونات Material — من غيرها كل الأيقونات تطلع مربعات فاضية.
  try {
    final f = File(
        '/home/sandbox/tc/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    final b = f.readAsBytesSync();
    await (FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.view(b.buffer))))
        .load();
  } catch (_) {}
}

/// شاشة بتفتح شيت أول ما تترسم — عشان نصور الشيت نفسه.
class _SheetHost extends StatefulWidget {
  final void Function(BuildContext) open;
  const _SheetHost(this.open);
  @override
  State<_SheetHost> createState() => _SheetHostState();
}

class _SheetHostState extends State<_SheetHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 400))
          .then((_) => widget.open(context));
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: Color(0xFF040A17),
        body: SizedBox.expand(),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget screen, {
    Future<void> Function()? seed,
    String? tapText,
    IconData? tapIcon,
    double preScroll = 0,
    int settleMs = 900,
    int afterTapMs = 900,
    EdgeInsets? viewPadding,
  }) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    if (viewPadding != null) {
      tester.view.padding = FakeViewPadding(
          top: viewPadding.top,
          bottom: viewPadding.bottom,
          left: viewPadding.left,
          right: viewPadding.right);
      tester.view.viewPadding = FakeViewPadding(
          top: viewPadding.top,
          bottom: viewPadding.bottom,
          left: viewPadding.left,
          right: viewPadding.right);
    }
    addTearDown(tester.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR: ${d.exception}');
    };
    await tester.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      if (seed != null) await seed();
      await tester.pumpWidget(host(screen));
      await Future<void>.delayed(Duration(milliseconds: settleMs));
    });
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    if (preScroll > 0) {
      await tester.drag(find.byType(Scrollable).first, Offset(0, -preScroll));
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 1100)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    if (tapText != null && find.text(tapText).evaluate().isNotEmpty) {
      await tester.tap(find.text(tapText).first, warnIfMissed: false);
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(Duration(milliseconds: afterTapMs)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    if (tapIcon != null && find.byIcon(tapIcon).evaluate().isNotEmpty) {
      await tester.tap(find.byIcon(tapIcon).first, warnIfMissed: false);
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(Duration(milliseconds: afterTapMs)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    tester.takeException();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));
  }

  // ── بيانات حقيقية: قراءة سابقة + علامات + آيات ملوّنة ────────────────
  Future<void> seedUser() async {
    for (final c in [1, 2, 3, 4, 5]) {
      AppState.markRead(42, c); // يوحنا
    }
    for (final c in [1, 2, 3]) {
      AppState.markRead(43, c); // أعمال
    }
    AppState.saveReading('يوحنا', 8, 12);
  // خطة القراءة: تلات أيام خلصوا (حالة تطبيق حقيقية).
  Plans.build();
  if (Plans.all.isNotEmpty) {
    for (var d = 1; d <= 3; d++) {
      AppState.togglePlanDay(Plans.all.first.id, d);
    }
  }
    for (final ref in ['يوحنا 3:16', 'مزمور 23:1', 'رومية 8:28']) {
      if (!AppState.isBookmarked(ref)) AppState.toggleBookmark(ref);
    }
    Highlights.map.value = {
      '42:8:12': 'cyan',
      '42:3:16': 'blue',
      '42:14:6': 'violet',
      '19:23:1': 'indigo',
      '45:8:28': 'cyan',
    };
  }

  // 01 الرئيسية
  testWidgets('01 home', (t) async {
    await shot(t, '01-home', const V3HomePage(), seed: seedUser);
  });

  // 01s الرئيسية بجابات SafeArea حقيقية (شريط حالة ٢٤dp + أزرار أندرويد ٢٤dp)
  testWidgets('01s home safe', (t) async {
    await shot(t, '01s-home-safe', const V3HomePage(),
        seed: seedUser, viewPadding: const EdgeInsets.only(top: 72, bottom: 72));
  });

  // 01t الرئيسية بعد التمرير — الكروت اللي تحت الصورة
  testWidgets('01t home safe scroll', (t) async {
    await shot(t, '01t-home-safe-scroll', const V3HomePage(),
        seed: seedUser, viewPadding: const EdgeInsets.only(top: 72, bottom: 72),
        preScroll: 420);
  });

  // 02 قايمة الأسفار
  testWidgets('02 books', (t) async {
    await shot(t, '02-books', const V3BooksPage(tab: 0), seed: seedUser);
  });

  // 02c قايمة الأسفار — العهد الجديد (مربعات)
  testWidgets('02c books nt', (t) async {
    await shot(t, '02c-books-nt', const V3BooksPage(tab: 1), seed: seedUser);
  });

  // 02b قايمة الأسفار — قسم القانونية الثانية جوه العهد القديم
  testWidgets('02b books section', (t) async {
    await shot(t, '02b-books-section', const V3BooksPage(tab: 0),
        seed: seedUser, preScroll: 9800);
  });

  // 03 القارئ
  testWidgets('03 reader', (t) async {
    await shot(t, '03-reader', const V3ReaderPage(bookIndex: 42, chapter: 8),
        seed: seedUser);
  });

  // 04 مشغّل الصوت جوه القارئ (بنفتح لوحة المشغّل)
  testWidgets('04 player', (t) async {
    // المشغّل نفسه: بننزل للنص اللي تحته شريط الصوت (الأصوات + سرعة + نوم + تنزيل).
    await shot(t, '04-player', const V3ReaderPage(bookIndex: 42, chapter: 8),
        seed: seedUser, preScroll: 620);
  });

  // 05 شيت الخط
  testWidgets('05 font sheet', (t) async {
    await shot(t, '05-font-sheet', const V3FontSheet(), seed: seedUser);
  });

  // 06 شيت الخلفية (القديم)
  testWidgets('06 background sheet', (t) async {
    await shot(
        t,
        '06-background-sheet',
        _SheetHost((c) => nxShowSettingsSheet(
              c,
              (_) => NxBackgroundSheet(
                activeId: AppState.bgId.value,
                onPick: AppState.setBg,
              ),
            )),
        seed: seedUser,
        settleMs: 1200);
  });

  // 07 الأصوات المحيطة
  testWidgets('07 ambient sheet', (t) async {
    await shot(
        t, '07-ambient-sheet', _SheetHost((c) => showV3AmbientSheet(c)),
        seed: seedUser, settleMs: 1200);
  });

  // 08 اختيار قارئ الإصحاحات (الشيت القديم)
  testWidgets('08 reader picker', (t) async {
    await shot(
        t,
        '08-reader-picker',
        _SheetHost((c) => showAgpeyaReaderSheet(c)),
        seed: seedUser,
        settleMs: 1400);
  });

  // 09 العلامات
  testWidgets('09 bookmarks', (t) async {
    await shot(t, '09-bookmarks', const V3BookmarksPage(), seed: seedUser);
  });

  // 10 الآيات الملونة
  testWidgets('10 highlights', (t) async {
    await shot(t, '10-highlights', const V3MorePage(), seed: seedUser,
        tapText: 'الآيات الملونة');
  });

  // 11 البحث
  testWidgets('11 search', (t) async {
    await shot(t, '11-search', const V3SearchPage(initialQuery: 'المحبة'),
        seed: seedUser, settleMs: 1400);
  });

  // 12 خطة القراءة
  testWidgets('12 plan', (t) async {
    await shot(t, '12-plan', const V3PlanPage(), seed: seedUser);
  });

  // 13 تقدّمي
  testWidgets('13 progress', (t) async {
    await shot(t, '13-progress', const V3ProgressPage(), seed: seedUser);
  });

  // 14 الإحصائيات
  testWidgets('14 stats', (t) async {
    await shot(t, '14-stats', const V3StatsPage(), seed: seedUser);
  });

  // 15 الأجبية
  testWidgets('15 agpeya', (t) async {
    await shot(t, '15-agpeya', const V3AgpeyaPage(), seed: seedUser);
  });

  // 16 قراءة ساعة من الأجبية
  testWidgets('16 agpeya read', (t) async {
    await shot(
        t,
        '16-agpeya-read',
        const V3AgpeyaReadPage(entryId: 'agpeya-terce', title: 'الساعة الثالثة'),
        seed: seedUser,
        settleMs: 1400);
  });

  // 17 قايمة التسبيحات (لسه قديمة)
  testWidgets('17 psalmody list', (t) async {
    await shot(t, '17-psalmody-list', const V3MorePage(), seed: seedUser,
        tapText: 'التسبيحات', afterTapMs: 1600);
  });

  // 18 قراءة لحن
  testWidgets('18 psalmody read', (t) async {
    late String id;
    late String title;
    await t.runAsync(() async {});
    final m = ContentRegistry.byId('psalmody');
    final e = m.entries.firstWhere((x) => x.localContent || x.sections.isNotEmpty);
    id = e.id;
    title = e.title;
    await shot(t, '18-psalmody-read',
        V3AgpeyaReadPage(entryId: id, title: title, moduleId: 'psalmody'),
        seed: seedUser, settleMs: 1600);
  });

  // 19 المنجلية
  testWidgets('19 mangalia', (t) async {
    await shot(t, '19-mangalia', const V3MangaliaPage(), seed: seedUser);
  });

  // 20 دلل أسبوع الآلام
  testWidgets('20 dallal', (t) async {
    await shot(t, '20-dallal', const V3MangaliaPage(), seed: seedUser,
        tapText: 'دلل أسبوع الآلام', afterTapMs: 1400);
  });

  // 21 صلوات القداس
  testWidgets('21 mass', (t) async {
    await shot(t, '21-mass', const V3MangaliaPage(), seed: seedUser,
        preScroll: 400, tapText: 'صلوات القداس', afterTapMs: 1600);
  });

  // 22 قارئ نصوص الصلوات
  testWidgets('22 liturgy read', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      final secs =
          docFromContent(await LocalContent.sections('khulagy', 'kh-qandil') ?? const []);
      screen = V3DocReadPage(title: 'صلاة القنديل', sections: secs);
    });
    await shot(t, '22-liturgy-read', screen, seed: seedUser);
  });

  // 23 القطمارس
  testWidgets('23 katameros', (t) async {
    await shot(t, '23-katameros', const V3KatamerosPage(), seed: seedUser,
        settleMs: 1400);
  });

  // 24 السنكسار
  testWidgets('24 synaxarium', (t) async {
    await shot(t, '24-synaxarium', const V3SynaxariumPage(), seed: seedUser,
        settleMs: 1400);
  });

  // 25 التقويم القبطي
  testWidgets('25 calendar', (t) async {
    await shot(t, '25-calendar', const V3CalendarPage(), seed: seedUser);
  });

  // 26 الإعدادات
  testWidgets('26 settings', (t) async {
    await shot(t, '26-settings', const V3SettingsPage(), seed: seedUser);
  });

  // 26b الإعدادات على خلفية صورة — عشان الزجاج والبلور يبانوا
  testWidgets('26b settings sea', (t) async {
    await shot(t, '26b-settings-sea', const V3SettingsPage(), seed: () async {
      await seedUser();
      AppState.setBg('sea');
    });
  });

  // 27 عن التطبيق
  testWidgets('27 about', (t) async {
    await shot(t, '27-about', const V3AboutPage(), seed: seedUser);
  });

  // 28 شاشة التهيئة
  testWidgets('28 setup', (t) async {
    await shot(t, '28-setup', const V3SetupPage(), seed: seedUser);
  });

  // 29 السبلاش
  testWidgets('29 splash', (t) async {
    await shot(t, '29-splash', const SplashScreen(progress: 0.65), seed: seedUser);
  });
}
