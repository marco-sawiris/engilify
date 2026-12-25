// رندر شامل لكل شاشات التطبيق — ملف مؤقت للفحص البصري (مش جزء من الـCI).
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/hosted_audio.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/word_timings.dart';
import 'package:engilify/newui/v3/readings_v3.dart';
import 'package:engilify/newui/v3/agpeya_v3.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
import 'package:engilify/newui/v3/liturgy_read_v3.dart';
import 'package:engilify/newui/v3/reader_tools_v3.dart';
import 'package:engilify/newui/v3/verse_sheets_v3.dart';
import 'package:engilify/newui/v3/font_sheet_v3.dart';
import 'package:engilify/newui/v3/player_bar_v3.dart';
import 'package:engilify/newui/v3/search_page_v3.dart';
import 'package:engilify/newui/v3/setup_page_v3.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/local_content.dart';
import 'package:engilify/content/liturgy_content.dart';
import 'final_test.dart' show host;

Future<void> loadFonts() async {
  for (final w in [400, 500, 600, 700, 800]) {
    final d = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    await (FontLoader('Cairo')..addFont(Future.value(d))).load();
  }
  final n = await rootBundle.load('assets/fonts/NotoNaskhArabic.ttf');
  await (FontLoader('Naskh')..addFont(Future.value(n))).load();
  const fams = <String, List<String>>{
    'Amiri': ['Amiri-Regular', 'Amiri-Bold'],
    'Almarai': ['Almarai-Regular', 'Almarai-Bold', 'Almarai-ExtraBold'],
    'Alexandria': ['Alexandria-300', 'Alexandria-400', 'Alexandria-500', 'Alexandria-800'],
    'ReadexPro': ['ReadexPro-200', 'ReadexPro-400', 'ReadexPro-500', 'ReadexPro-700'],
  };
  for (final e in fams.entries) {
    final loader = FontLoader(e.key);
    for (final f in e.value) {
      final d = await rootBundle.load('assets/fonts/$f.ttf');
      loader.addFont(Future.value(d));
    }
    await loader.load();
  }
  try {
    final f = File('${Platform.environment['HOME']}/tc/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    final b = f.readAsBytesSync();
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(b.buffer)))).load();
  } catch (_) {}
}

/// بيفتح شيت فوق الصفحة نفسها أول ما تتبني.
class WithSheet extends StatefulWidget {
  const WithSheet({super.key, required this.page, required this.open});
  final Widget page;
  final void Function(BuildContext) open;
  @override
  State<WithSheet> createState() => _WithSheetState();
}

class _WithSheetState extends State<WithSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.open(context));
  }

  @override
  Widget build(BuildContext context) => widget.page;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shoot(WidgetTester t, String name, Widget page,
      {void Function(BuildContext)? open,
      Future<void> Function()? setup,
      Map<String, Object>? prefs,
      double scrollTo = 0,
      int settleMs = 1600,
      int afterMs = 900,
      double navInsetDp = 0,
      Future<void> Function(WidgetTester)? tapAfter}) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    tester_view(t);
    // محاكاة شريط تنقل أندرويد بـ٣ أزرار (٤٨dp) عشان نتأكد إن المساحة
    // اللي ورا الأزرار بقت لون صافي مش صورة (ماركو ٢٤/١٢).
    if (navInsetDp > 0) {
      t.view.viewPadding = FakeViewPadding(bottom: navInsetDp * 3);
    }
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final s = d.exceptionAsString().split('\n').first;
      if (s.contains('MissingPluginException') || s.contains('Timer is still pending')) return;
      // ignore: avoid_print
      print('WIDGET-ERROR[$name]: $s');
    };
    await t.runAsync(() async {
      await loadFonts();
      SharedPreferences.setMockInitialValues(prefs ?? {});
      await AppState.init();
      AppState.setDisplayMode(0);
      AppState.booksLayout.value = 'squares';
      await Bible.load();
      if (setup != null) await setup();
    });
    await t.pumpWidget(host(open == null ? page : WithSheet(page: page, open: open)));
    await t.runAsync(
        () => Future<void>.delayed(Duration(milliseconds: settleMs)));
    await t.pump(const Duration(milliseconds: 300));
    if (open != null) {
      await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: afterMs)));
      await t.pump(const Duration(milliseconds: 400));
    }
    if (tapAfter != null) {
      await tapAfter(t);
      await t.pump(const Duration(milliseconds: 400));
    }
    if (scrollTo > 0) {
      final sc = find.byType(Scrollable);
      if (sc.evaluate().isNotEmpty) {
        // نختار أطول سكرول رأسي (الصفحة نفسها)، مش أي سكرول جوه الصفحة.
        ScrollableState? best;
        for (final e in sc.evaluate()) {
          final st = (e as StatefulElement).state as ScrollableState;
          if (st.position.axisDirection != AxisDirection.down) continue;
          if (best == null || st.position.maxScrollExtent > best.position.maxScrollExtent) {
            best = st;
          }
        }
        final st = best ?? t.state<ScrollableState>(sc.first);
        st.position.jumpTo(scrollTo == 999999 ? st.position.maxScrollExtent : scrollTo);
        await t.pump(const Duration(milliseconds: 350));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
        await t.pump(const Duration(milliseconds: 250));
      }
    }
    t.takeException();
    FlutterError.onError = prev;
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../sweep/$name.png'));
    // تفريغ المؤقتات اللي بيسيبها ستاجر الأنيميشن، وإلا التست بيفشل بعد الرندر.
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  }

  // 01–02 الرئيسية
  testWidgets('01-home', (t) async => shoot(t, '01-home', const V3HomePage()));
  testWidgets('02-home-bottom', (t) async =>
      shoot(t, '02-home-bottom', const V3HomePage(), scrollTo: 999999));

  // 03–06 أوضاع عرض الأسفار الأربعة
  for (final (n, layout) in [
    ('03-bible-books-squares', 'squares'),
    ('04-bible-books-grid', 'grid'),
    ('05-bible-books-list', 'list'),
    ('06-bible-books-compact', 'compact'),
  ]) {
    testWidgets(n, (t) async {
      await shoot(t, n, const V3BooksPage(),
          setup: () async => AppState.booksLayout.value = layout);
    });
  }

  // 07–09 القارئ بثلاث طرق عرض
  for (final (n, mode, sv) in [
    ('07-reader-full', 0, 0),
    ('08-reader-focus', 1, 5),
    ('09-reader-paragraph', 2, 0),
  ]) {
    testWidgets(n, (t) async {
      await shoot(t, n, V3ReaderPage(bookIndex: 42, chapter: 8, startVerse: sv),
          setup: () async => AppState.setDisplayMode(mode));
    });
  }

  // 10–14 شيتات القارئ
  testWidgets('10-sheet-display', (t) async {
    await shoot(t, '10-sheet-display', const V3ReaderPage(bookIndex: 42, chapter: 8),
        open: (c) => showV3DisplaySheet(c));
  });
  testWidgets('11-sheet-font-size', (t) async {
    await shoot(t, '11-sheet-font-size', const V3ReaderPage(bookIndex: 42, chapter: 8),
        open: (c) => showV3SizeSheet(c));
  });
  testWidgets('12-sheet-font-family', (t) async {
    await shoot(t, '12-sheet-font-family', const V3ReaderPage(bookIndex: 42, chapter: 8),
        open: (c) => showV3FontSheet(c));
  });
  testWidgets('13-sheet-background', (t) async {
    await shoot(t, '13-sheet-background', const V3ReaderPage(bookIndex: 42, chapter: 8),
        open: (c) => showV3BackgroundSheet(c), settleMs: 2200);
  });
  testWidgets('14-sheet-sound', (t) async {
    await shoot(t, '14-sheet-sound', const V3ReaderPage(bookIndex: 42, chapter: 8),
        open: (c) => showV3AmbientSheet(c), settleMs: 2200);
  });
  testWidgets('15-sheet-tafsir', (t) async {
    await shoot(t, '15-sheet-tafsir', const V3ReaderPage(bookIndex: 42, chapter: 8),
        open: (c) => showV3CommentarySheet(c, bookIndex: 42, chapter: 8),
        settleMs: 2200, afterMs: 1600);
  });

  // 16 البحث
  testWidgets('16-search', (t) async {
    await shoot(t, '16-search', const V3SearchPage(initialQuery: 'نور'), settleMs: 2400);
  });

  // 17–19 الأجبية
  testWidgets('17-agpeya-hub', (t) async {
    await shoot(t, '17-agpeya-hub', const V3AgpeyaPage());
  });
  testWidgets('18-agpeya-prayer', (t) async {
    await shoot(t, '18-agpeya-prayer',
        const V3AgpeyaReadPage(entryId: 'agpeya-terce', title: 'صلاة الساعة الثالثة'),
        settleMs: 2400);
  });
  testWidgets('19-agpeya-player', (t) async {
    final secs = (await AgpeyaContent.sections('agpeya-terce'))!;
    await shoot(
        t,
        '19-agpeya-player',
        V3Agpeya(
          selectedHour: 1,
          hourTitle: 'صلاة الساعة الثالثة',
          hourSub: 'تذكار حلول الروح القدس · 18 دقيقة',
          rows: [
            for (final s in secs.take(6))
              (s.title, s.paragraphs.isEmpty ? '' : s.paragraphs.first.replaceAll('\n', ' '), 1),
          ],
          playing: true,
          nowPos: '04:12',
          totalPos: '18:24',
          progress: 0.23,
          nowRow: 2,
          reader: 'نصحي عبد المسيح',
        ));
  });

  // 20 القراءات اليومية
  testWidgets('20-readings', (t) async {
    await shoot(t, '20-readings', const V3ReadingsPage(), settleMs: 2400);
  });

  // 21–29 المنجلية وكل صف جواها
  testWidgets('21-mangalia', (t) async {
    await shoot(t, '21-mangalia', const V3MangaliaPage());
  });
  testWidgets('22-katameros', (t) async {
    await shoot(t, '22-katameros', const V3KatamerosPage(), settleMs: 2400);
  });
  testWidgets('23-synaxarium', (t) async {
    await shoot(t, '23-synaxarium', const V3SynaxariumPage(), settleMs: 2400);
  });
  testWidgets('24-psalmody', (t) async {
    await shoot(t, '24-psalmody',
        V3ModulePage(module: ContentRegistry.byId('psalmody')), settleMs: 2400);
  });
  testWidgets('25-dallal', (t) async {
    await shoot(t, '25-dallal', V3DallalPage(onNav: (_) {}), settleMs: 2400);
  });
  testWidgets('26-qandil', (t) async {
    await shoot(
        t,
        '26-qandil',
        V3DocListPage(
          title: 'صلاة القنديل',
          sub: 'سر مسحة المرضى',
          icon: Icons.local_fire_department_rounded,
          posKey: 'kh-qandil',
          load: () async => docFromContent(
              await LocalContent.sections('khulagy', 'kh-qandil') ?? const []),
        ),
        settleMs: 2400);
  });
  testWidgets('27-lakan', (t) async {
    await shoot(
        t,
        '27-lakan',
        V3DocGroupPage(
          title: 'صلوات اللقان',
          sub: 'اللقانات الثلاثة',
          onNav: (_) {},
          items: [
            ('لقان عيد الرسل', 'اللقانات الثلاثة',
                () async => docFromLiturgy(await LiturgyContent.sections(LiturgyContent.lakan, itemIndex: 0))),
            ('لقان خميس العهد', 'اللقانات الثلاثة',
                () async => docFromLiturgy(await LiturgyContent.sections(LiturgyContent.lakan, itemIndex: 1))),
            ('لقان عيد الغطاس', 'اللقانات الثلاثة',
                () async => docFromLiturgy(await LiturgyContent.sections(LiturgyContent.lakan, itemIndex: 2))),
          ],
        ),
        settleMs: 2400);
  });
  testWidgets('28-sagda', (t) async {
    await shoot(
        t,
        '28-sagda',
        V3DocListPage(
          title: 'صلاة السجدة',
          sub: 'صلاة السجدة',
          icon: Icons.self_improvement_rounded,
          posKey: 'sagda',
          load: () async =>
              docFromLiturgy(await LiturgyContent.sections(LiturgyContent.sagda)),
        ),
        settleMs: 2400);
  });
  testWidgets('29-khulagi', (t) async {
    await shoot(
        t,
        '29-khulagi',
        V3DocGroupPage(
          title: 'صلوات القداس',
          sub: 'رفع بخور باكر · الباسيلي · الغريغوري',
          icon: Icons.church_rounded,
          cardNote: 'الأجزاء الخمسة من الخولاجي',
          unit: ('صلاة واحدة', 'صلاة وصلاة', 'صلوات', 'صلاة'),
          onNav: (_) {},
          items: [
            for (final (label, id) in const [
              ('رفع بخور باكر', 'kh-vespers'),
              ('القداس الباسيلي', 'kh-basil'),
              ('القداس الغريغوري', 'kh-gregory'),
              ('القداس الكيرلسي', 'kh-cyril'),
              ('القسمة', 'sv-kesma'),
            ])
              (
                label,
                'الخولاجي',
                () async => docFromContent(
                    await LocalContent.sections('khulagy', id) ?? const [])
              ),
          ],
        ),
        settleMs: 2400);
  });

  // 30 المزيد
  testWidgets('30-more', (t) async {
    await shoot(t, '30-more', const V3MorePage(),
        prefs: {'bookmarks': ['يوحنا 3', 'مزامير 23', 'رومية 8']});
  });

  // 31–35 شاشات «المزيد»
  testWidgets('31-bookmarks', (t) async {
    await shoot(t, '31-bookmarks', const V3BookmarksPage(),
        prefs: {
          'bookmarks': ['يوحنا 3', 'مزامير 23', 'رومية 8', 'متى 5']
        });
  });
  testWidgets('32-stats', (t) async {
    await shoot(t, '32-stats', const V3StatsPage());
  });
  testWidgets('33-progress', (t) async {
    await shoot(t, '33-progress', const V3ProgressPage());
  });
  testWidgets('34-plan', (t) async {
    await shoot(t, '34-plan', const V3PlanPage());
  });
  testWidgets('35-about', (t) async {
    await shoot(t, '35-about', const V3AboutPage());
  });

  // 36–39 الإعدادات (٣ أجزاء) + شيت الخلفية
  testWidgets('36-settings-top', (t) async {
    await shoot(t, '36-settings-top', const V3SettingsPage());
  });
  testWidgets('37-settings-bottom', (t) async {
    await shoot(t, '37-settings-bottom', const V3SettingsPage(), scrollTo: 999999);
  });

  // 40 إعداد القراءة
  testWidgets('38-setup', (t) async {
    await shoot(t, '38-setup', const V3SetupPage(), settleMs: 2200);
  });

  // 41 التقويم
  // 46–48 شاشة القراءات بعد عنوان السنكسار في الوسط + أكتر من قديس (ماركو ٢٤/١٢)
  testWidgets('46-readings-synaxarium', (t) async {
    await shoot(t, '46-readings-synaxarium', const V3ReadingsPage(), settleMs: 2400);
  });
  testWidgets('47-readings-qatameros', (t) async {
    await shoot(t, '47-readings-qatameros', const V3ReadingsPage(tab: 1),
        settleMs: 2400);
  });
  testWidgets('48-readings-multi-saints', (t) async {
    await shoot(
        t,
        '48-readings-multi-saints',
        const V3Readings(
          title: 'القراءات اليومية — 15 كيهك',
          sub: '24 ديسمبر',
          tab: 0,
          navActive: 3,
          saints: [
            (
              'نياحة القديس غريغوريوس الارمني',
              'في مثل هذا اليوم تنيح القديس غريغوريوس بطريارك الأرمن والشهيد بغير سفح دم. هذا القديس كما ذكرنا في اليوم التاسع عشر من شهر توت، قد عذبه تريداته ملك الأرمن في سنة 272 م بسبب مخالفته له في عبادة الأوثان.'
            ),
            (
              'نياحة القديس الأنبا باخوميوس أب الشركة',
              'وُلد في نحو سنة 292 م من أبوين وثنيين، ولما بلغ العشرين جُند في الجيش الروماني، وأقام في طيبة. اعتنق المسيحية وتتلمذ على يد الأنبا بلامون، وأسس أول دير للشركة في طبنة.'
            ),
            (
              'تذكار القديسة مريم المصرية',
              'قصدت أورشليم مع الحجاج، ومنعت من دخول الكنيسة، فندمت أمام أيقونة السيدة العذراء، وذهبت إلى البرية الشرقية حيث عاشت سبعة وأربعين عامًا في النسك.'
            ),
          ],
        ),
        settleMs: 2400);
  });

  // 45 المنجلية بعد ترتيب البلوكات أفقي (ماركو ٢٤/١٢)
  testWidgets('45-mangalia-after', (t) async {
    await shoot(t, '45-mangalia-after', const V3MangaliaPage());
  });

  // 49 المنجلية بعد تقصير وصف كارت الهيدر (ماركو ٢٤/١٢)
  testWidgets('49-mangalia-desc', (t) async {
    await shoot(t, '49-mangalia-desc', const V3MangaliaPage());
  });

  // 44 شاشة القراءات بعد شيل الإطار الخارجي للتابات (ماركو ٢٤/١٢)
  testWidgets('44-readings-tabs-after', (t) async {
    await shoot(t, '44-readings-tabs-after', const V3ReadingsPage(), settleMs: 2400);
  });

  // 43 شاشة القراءات بعد شيل الأفاتار (ماركو ٢٤/١٢)
  testWidgets('43-readings-after', (t) async {
    await shoot(t, '43-readings-after', const V3ReadingsPage(), settleMs: 2400);
  });

  // 42 شيت التفسير بعد تعتيم اللي وراه (ماركو ٢٤/١٢)
  testWidgets('42-tafsir-after', (t) async {
    await shoot(t, '42-tafsir-after', const V3ReaderPage(bookIndex: 42, chapter: 8),
        open: (c) => showV3CommentarySheet(c, bookIndex: 42, chapter: 8),
        settleMs: 2200, afterMs: 1600);
  });

  // 40–41 بعد تغيير اسم التاب لـ«الإعدادات» (ماركو ٢٤/١٢)
  testWidgets('40-bar-after', (t) async {
    await shoot(t, '40-bar-after', const V3HomePage());
  });
  testWidgets('41-screen-after', (t) async {
    await shoot(t, '41-screen-after', const V3MorePage());
  });

  // 50-51 القطمارس بعد ما الاسم بقى كامل والمرجع بيظهر بالدوس (ماركو ٢٤/١٢)
  testWidgets('50-readings-qatameros', (t) async {
    await shoot(t, '50-readings-qatameros', const V3ReadingsPage(tab: 1), settleMs: 2400);
  });
  testWidgets('51-readings-qatameros-tap', (t) async {
    await shoot(t, '51-readings-qatameros-tap', const V3ReadingsPage(tab: 1),
        settleMs: 2400,
        tapAfter: (t) async {
          final row = find.text('مزمور العشية');
          if (row.evaluate().isNotEmpty) await t.tap(row.first);
        });
  });

  // ==== الثيم الفاتح (ماركو ٢٤/١٢): نفس الشاشات بخلفية «أبيض سادة» ====
  // الخلفية الفاتحة هي اللي بتقلب V3.ink/veil، مفيش سويتش ثيم منفصل.
  const lightBg = {'bg_v3': 'c-white'};
  testWidgets('light3-01-home', (t) async {
    await shoot(t, 'light3-01-home', const V3HomePage(), prefs: lightBg, settleMs: 2400);
  });
  // الرئيسية بكارت «تابع» + كارت «الإحصائيات» جنبه (ماركو ٢٤/١٢).
  testWidgets('light3-15-home-stats', (t) async {
    await shoot(t, 'light3-15-home-stats', const V3HomePage(),
        prefs: {
          'bg_v3': 'c-white',
          'lastBook': 'يوحنا',
          'lastChapter': 8,
        },
        settleMs: 2400);
  });
  testWidgets('light3-16-home', (t) async {
    await shoot(t, 'light3-16-home', const V3HomePage(),
        prefs: {'bg_v3': 'c-white', 'lastBook': 'يوحنا', 'lastChapter': 8},
        settleMs: 2400);
  });

  testWidgets('light3-16-home-nav', (t) async {
    await shoot(t, 'light3-16-home-nav', const V3HomePage(),
        prefs: {'bg_v3': 'c-white', 'lastBook': 'يوحنا', 'lastChapter': 8},
        settleMs: 2400, navInsetDp: 48);
  });

  testWidgets('02c-home-dark', (t) async {
    await shoot(t, '02c-home-dark', const V3HomePage(),
        prefs: {'lastBook': 'يوحنا', 'lastChapter': 8}, settleMs: 2400);
  });

  testWidgets('02c-home-dark-nav', (t) async {
    await shoot(t, '02c-home-dark-nav', const V3HomePage(),
        prefs: {'lastBook': 'يوحنا', 'lastChapter': 8},
        settleMs: 2400, navInsetDp: 48);
  });

  // نفس صف الكروت في الثيم الغامق (ماركو ٢٤/١٢: رندر للنسختين).
  testWidgets('02b-home-cards-dark', (t) async {
    await shoot(t, '02b-home-cards-dark', const V3HomePage(),
        prefs: {'lastBook': 'يوحنا', 'lastChapter': 8},
        settleMs: 2400,
        scrollTo: 999999);
  });
  testWidgets('light3-02-bible', (t) async {
    await shoot(t, 'light3-02-bible', const V3BooksPage(),
        prefs: lightBg,
        setup: () async => AppState.booksLayout.value = 'list');
  });
  // تظليل كلمة بكلمة من توقيتات حقيقية (نصحي — يوحنا ٨) — ٢٥/١٢.
  for (final theme in ['light', 'dark']) {
    testWidgets('word-sync-$theme', (t) async {
      final raw = jsonDecode(
          File('/home/sandbox/wt/nosshy-jhn8.json').readAsStringSync());
      V3ReaderPage.debugTimings = WordTimings.fromJson(raw);
      V3ReaderPage.debugPlayMs = 16700;
      await shoot(
          t,
          'word-sync-$theme',
          const V3ReaderPage(bookIndex: 42, chapter: 8),
          prefs: theme == 'light'
              ? {...lightBg, 'bible_voice': 'د.عادل نصحي'}
              : {'bible_voice': 'د.عادل نصحي'},
          settleMs: 2600);
      V3ReaderPage.debugTimings = null;
      V3ReaderPage.debugPlayMs = null;
    });
  }

  // نفس التظليل لكن من غير حقن: بيتحمّل من الشبكة (engilify-timings) —
  // بيختبر المسار الحقيقي كامل (٢٥/١٢).
  testWidgets('word-sync-net', (t) async {
    V3ReaderPage.debugPlayMs = 16700;
    await shoot(t, 'word-sync-net', const V3ReaderPage(bookIndex: 42, chapter: 8),
        prefs: {...lightBg, 'bible_voice': 'د.عادل نصحي'}, settleMs: 5000);
    V3ReaderPage.debugPlayMs = null;
  });

  // شكل التظليل: «كل ما اتقرأ» (الافتراضي) و«الكلمة الحالية فقط» — ٢٥/١٢.
  for (final trail in [true, false]) {
    testWidgets('sync-trail-$trail', (t) async {
      final raw = jsonDecode(
          File('/home/sandbox/wt/nosshy-jhn8.json').readAsStringSync());
      V3ReaderPage.debugTimings = WordTimings.fromJson(raw);
      V3ReaderPage.debugPlayMs = 16700;
      await shoot(
          t,
          'sync-trail-$trail',
          const V3ReaderPage(bookIndex: 42, chapter: 8),
          prefs: {
            ...lightBg,
            'bible_voice': 'د.عادل نصحي',
            'sync_trail': trail,
          },
          settleMs: 2600);
      V3ReaderPage.debugTimings = null;
      V3ReaderPage.debugPlayMs = null;
    });
  }

  // نفس الخيار في الأجبية (ساعة الثالثة).
  for (final trail in [true, false]) {
    testWidgets('agpeya-trail-$trail', (t) async {
      V3AgpeyaReadPage.debugSectionProgress = 0.55;
      await shoot(
          t,
          'agpeya-trail-$trail',
          const V3AgpeyaReadPage(
              entryId: 'agpeya-terce', title: 'صلاة الساعة الثالثة'),
          prefs: {...lightBg, 'sync_trail': trail},
          settleMs: 2600);
      V3AgpeyaReadPage.debugSectionProgress = null;
    });
  }

  // شيت الإعدادات وفيه اختيار شكل التظليل.
  testWidgets('sync-sheet', (t) async {
    await shoot(t, 'sync-sheet', const V3ReaderPage(bookIndex: 42, chapter: 8),
        prefs: {...lightBg, 'bible_voice': 'د.عادل نصحي'},
        open: (c) => showV3OptionsSheet(c, bookIndex: 42, chapter: 8),
        settleMs: 2600,
        afterMs: 1400,
        tapAfter: (t) async {
          // نوصل لقسم «تظليل مع الصوت» جوه الشيت بالسحب.
          await t.drag(find.text('حجم ووزن الخط'), const Offset(0, -620));
          await t.pump(const Duration(milliseconds: 400));
        });
  });

  // القارئ الجديد: إنجيل مرقس باللحن — المعلم إبراهيم عياد (٢٤/١٢).
  testWidgets('light3-17-mark-ibrahim', (t) async {
    await shoot(t, 'light3-17-mark-ibrahim',
        const V3ReaderPage(bookIndex: 40, chapter: 1),
        prefs: lightBg, settleMs: 2600);
  });
  testWidgets('02d-mark-ibrahim-dark', (t) async {
    await shoot(t, '02d-mark-ibrahim-dark',
        const V3ReaderPage(bookIndex: 40, chapter: 1),
        settleMs: 2600);
  });

  testWidgets('light3-03-reader', (t) async {
    await shoot(t, 'light3-03-reader', const V3ReaderPage(bookIndex: 42, chapter: 8),
        prefs: lightBg, settleMs: 2400);
  });
  testWidgets('light3-11-bible-squares', (t) async {
    await shoot(t, 'light3-11-bible-squares', const V3BooksPage(),
        prefs: lightBg,
        setup: () async => AppState.booksLayout.value = 'squares');
  });
  testWidgets('light3-12-bible-grid', (t) async {
    await shoot(t, 'light3-12-bible-grid', const V3BooksPage(),
        prefs: lightBg,
        setup: () async => AppState.booksLayout.value = 'grid');
  });

  testWidgets('light3-13-bible-layout-compact', (t) async {
    await shoot(t, 'light3-13-bible-layout-compact', const V3BooksPage(),
        prefs: lightBg,
        setup: () async => AppState.booksLayout.value = 'compact');
  });
  testWidgets('light3-14-bible-layout-list', (t) async {
    await shoot(t, 'light3-14-bible-layout-list', const V3BooksPage(),
        prefs: lightBg,
        setup: () async => AppState.booksLayout.value = 'list');
  });

  testWidgets('light3-10-sheet-display', (t) async {
    await shoot(t, 'light3-10-sheet-display',
        const V3ReaderPage(bookIndex: 42, chapter: 8),
        prefs: lightBg, open: (c) => showV3DisplaySheet(c));
  });
  testWidgets('light2-04-agpeya', (t) async {
    await shoot(t, 'light2-04-agpeya', const V3AgpeyaPage(), prefs: lightBg, settleMs: 2400);
  });
  // أزرار طريقة العرض في الأجبية (ماركو ٢٤/١٢): الأربع أوضاع.
  for (final v in ['compact', 'list', 'squares', 'grid']) {
    testWidgets('light3-agpeya-$v', (t) async {
      await shoot(t, 'light3-agpeya-$v', const V3AgpeyaPage(),
          prefs: lightBg,
          settleMs: 2400,
          setup: () async => AppState.agpeyaLayout.value = v);
    });
  }

  testWidgets('light3-05-mangalia', (t) async {
    await shoot(t, 'light3-05-mangalia', const V3MangaliaPage(), prefs: lightBg, settleMs: 2400);
  });
  testWidgets('light3-06-readings', (t) async {
    await shoot(t, 'light3-06-readings', const V3ReadingsPage(), prefs: lightBg, settleMs: 2400);
  });
  testWidgets('light2-07-settings', (t) async {
    await shoot(t, 'light2-07-settings', const V3SettingsPage(), prefs: lightBg, settleMs: 2400);
  });
  testWidgets('light2-08-search', (t) async {
    await shoot(t, 'light2-08-search', const V3SearchPage(initialQuery: 'نور'),
        prefs: lightBg, settleMs: 2600);
  });
  testWidgets('light2-09-tafsir', (t) async {
    await shoot(t, 'light2-09-tafsir', const V3ReaderPage(bookIndex: 42, chapter: 8),
        prefs: lightBg,
        open: (c) => showV3CommentarySheet(c, bookIndex: 42, chapter: 8),
        settleMs: 2400, afterMs: 1800);
  });
  testWidgets('light2-10-font-sheet', (t) async {
    await shoot(t, 'light2-10-font-sheet', const V3ReaderPage(bookIndex: 42, chapter: 8),
        prefs: lightBg, open: (c) => showV3FontSheet(c), settleMs: 2400, afterMs: 1400);
  });

  testWidgets('colors-light', (t) async {
    await shoot(t, 'colors-light', const V3ReaderPage(bookIndex: 42, chapter: 8),
        prefs: lightBg, open: (c) => showV3FontSheet(c), settleMs: 2400, afterMs: 1400);
  });
  testWidgets('colors-dark', (t) async {
    await shoot(t, 'colors-dark', const V3ReaderPage(bookIndex: 42, chapter: 8),
        open: (c) => showV3FontSheet(c), settleMs: 2400, afterMs: 1400);
  });

  // الستار بجرجس فلتاؤس (ماركو ٢٤/١٢): جرجس بقى له تسجيل للستار
  testWidgets('veil-gerges', (t) async {
    // ignore: avoid_print
    print('VEIL_URL=' + (agpeyaUrlFor('جرجس فلتاؤس', 'agpeya-veil') ?? 'NULL'));
    await shoot(t, 'veil-gerges', const V3AgpeyaPage(startHour: 6),
        prefs: lightBg,
        setup: () async => AgpeyaPlayer.instance.readerName = 'جرجس فلتاؤس',
        settleMs: 2600);
  });

  testWidgets('colors-off', (t) async {
    await shoot(t, 'colors-off', const V3ReaderPage(bookIndex: 42, chapter: 8),
        prefs: lightBg,
        setup: () async => AppState.setSyncColor(null),
        open: (c) => showV3FontSheet(c), settleMs: 2400, afterMs: 1400);
  });

  testWidgets('audio-white', (t) async {
    await shoot(t, 'audio-white', const V3ReaderPage(bookIndex: 42, chapter: 8),
        prefs: lightBg,
        setup: () async => V3PlayerBar.debugWhiteText = true,
        settleMs: 2400);
  });

  testWidgets('39-calendar', (t) async {
    await shoot(t, '39-calendar', const V3CalendarPage(), settleMs: 2200);
  });
}

void tester_view(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2340);
  t.view.devicePixelRatio = 3.0;
  addTearDown(t.view.reset);
}
