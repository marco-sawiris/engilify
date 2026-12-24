import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/hosted_audio.dart' show agpeyaUrlFor;
import 'package:engilify/content/daily_readings.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/agpeya_v3.dart';
import 'package:engilify/newui/v3/readings_v3.dart';
import 'package:engilify/newui/v3/books_v3.dart';
import 'package:engilify/screens/bible_screen.dart' show bookHeaderAsset;
import 'package:engilify/newui/v3/reader_v3.dart';
import 'package:engilify/newui/v3/search_v3.dart';
import 'package:engilify/newui/v3/more_v3.dart';
import 'package:engilify/newui/v3/font_sheet_v3.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/library_v3.dart';
import 'package:engilify/newui/v3/entries_v3.dart';
import 'package:engilify/newui/v3/coptic_v3.dart';
import 'package:engilify/newui/v3/progress_v3.dart';
import 'package:engilify/newui/v3/liturgy_v3.dart';
import 'package:engilify/newui/v3/setup_v3.dart';
import 'package:engilify/newui/settings_screen.dart';
import 'package:engilify/newui/hub.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/liturgy_read_v3.dart';
import 'package:engilify/newui/v3/search_page_v3.dart';
import 'package:engilify/content/local_content.dart';
import 'package:engilify/screens/liturgy_screen.dart';
import 'package:engilify/content/liturgy_content.dart';
import 'package:engilify/newui/search_screen.dart';
import 'package:engilify/newui/v3/verse_sheets_v3.dart';
import 'package:engilify/highlights.dart';
import 'package:engilify/daily_verse.dart' show dailyVerseRef;
import 'package:engilify/reading_plan.dart';
import 'package:engilify/screens/module_screen.dart';
import 'package:engilify/content/models.dart';
import 'package:engilify/newui/widgets.dart';
import 'package:engilify/newui/v3/v3.dart' show formatRef;
import 'package:engilify/tracks.dart';
import 'package:engilify/highlights.dart';
import 'package:engilify/commentary.dart';
import 'package:engilify/screens/psalmody_screen.dart' show kPsalmodyCategoryIcon;
import 'package:engilify/newui/v3/player_v3.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/listen_stats.dart';
import 'package:engilify/reading_plan.dart';
import 'final_test.dart' show host;

Future<void> loadFonts() async {
  for (final w in [400, 500, 600, 700, 800]) {
    final d = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    await (FontLoader('Cairo')..addFont(Future.value(d))).load();
  }
  final n = await rootBundle.load('assets/fonts/NotoNaskhArabic.ttf');
  await (FontLoader('Naskh')..addFont(Future.value(n))).load();
  // باقي عائلات النص الكتابي: لازم كلها تتحمّل عشان الرندر يبان زي التطبيق.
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
  try {
    final f = File('/home/sandbox/tc/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    final b = f.readAsBytesSync();
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(b.buffer)))).load();
  } catch (_) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shoot(WidgetTester tester, Widget screen, String name,
      {Future<void> Function()? setup,
      int extraPumps = 0,
      int settleMs = 400,
      String? tap,
      Key? tapKey,
      int tapTimes = 1,
      double scrollBy = 0,
      double preScroll = 0,
      Offset? longPressAt,
      int waitMs = 0}) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prevOnError);
    Object? firstErr;
    FlutterError.onError = (d) {
      firstErr ??= d.exception;
      // ignore: avoid_print
      print('WIDGET-ERROR: ${d.exception}');
      // ignore: avoid_print
      print('DETAIL: ${d.toString().split('\n').take(40).join(' | ')}');
    };
    await tester.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      if (setup != null) await setup();
      await tester.pumpWidget(host(screen));
      await Future<void>.delayed(Duration(milliseconds: settleMs));
    });
    await tester.pump(const Duration(milliseconds: 250));
    for (var i = 0; i < extraPumps; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    if (preScroll > 0) {
      await tester.drag(find.byType(Scrollable).first, Offset(0, -preScroll));
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    if (tapKey != null) {
      for (var k = 0; k < tapTimes; k++) {
        await tester.tap(find.byKey(tapKey), warnIfMissed: false);
        await tester.pump();
      }
      await tester.runAsync(
          () => Future<void>.delayed(Duration(milliseconds: waitMs == 0 ? 700 : waitMs)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    if (tap != null) {
      await tester.tap(find.text(tap).first, warnIfMissed: false);
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(Duration(milliseconds: waitMs == 0 ? 700 : waitMs)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    if (longPressAt != null) {
      await tester.longPressAt(longPressAt);
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 500)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    if (scrollBy > 0) {
      await tester.drag(find.byType(Scrollable).first, Offset(0, -scrollBy));
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/$name.png'));
  }

  testWidgets('home', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await Bible.load();
      final ch = Bible.books[42].chapters[7];
      final d = await DailyReadingsStore.forDate(DateTime(2026, 12, 16));
      screen = V3Home(
        datePill: d == null ? '7 كيهك — 16 ديسمبر' : '${d.coptic.replaceAll(' 1743', '')} — 16 ديسمبر',
        verse: '«${ch[11]}»',
        verseRef: 'يوحنا 8:12',
      );
    });
    await shoot(t, screen, 'home');
  });

  testWidgets('agpeya', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      final secs = (await AgpeyaContent.sections('agpeya-terce'))!;
      screen = V3Agpeya(rows: [
        for (final s in secs.take(5))
          (
            s.title,
            s.paragraphs.isEmpty ? '' : s.paragraphs.first.replaceAll('\n', ' '),
            s.title.contains('مقدمة') ? 0 : (s.title.contains('مزمور') || s.title.contains('مزامير') ? 1 : 2),
          ),
      ]);
    });
    await shoot(t, screen, 'agpeya');
  });

  testWidgets('readings', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      final d = await DailyReadingsStore.forDate(DateTime(2026, 12, 16));
      final rows = <(String, String, bool)>[];
      for (final sv in d?.services ?? const <DailyService>[]) {
        for (final r in sv.readings) {
          rows.add((r.type, r.ref, r.hasText));
        }
      }
      final syn = d?.synaxariumEntries ?? const <(String, String)>[];
      screen = V3Readings(
        title: d == null ? 'القراءات اليومية' : 'القراءات اليومية — ${d.coptic.split(' ').take(2).join(' ')}',
        sub: d == null ? '' : '16 ديسمبر · قبطي: ${d.coptic}',
        saintTitle: syn.isEmpty ? 'لا يوجد سنكسار لهذا اليوم' : syn.first.$1,
        saintText: syn.isEmpty ? '' : syn.first.$2,
        readings: rows,
      );
    });
    await shoot(t, screen, 'readings');
  });
  testWidgets('books', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await Bible.load();
      final nt = <(String, int, bool, String)>[];
      for (var i = 0; i < Bible.books.length; i++) {
        final b = Bible.books[i];
        if (b.ot) continue;
        nt.add((b.name, b.chapterCount, i < 66,
            bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.jpg'));
      }
      screen = V3Books(
        layout: 'grid',
        sub: '${nt.length} سفرًا · العهد الجديد',
        books: nt.take(9).toList(),
      );
    });
    await shoot(t, screen, 'books');
  });

  testWidgets('books_list', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await Bible.load();
      final nt = <(String, int, bool, String)>[];
      for (var i = 0; i < Bible.books.length; i++) {
        final b = Bible.books[i];
        if (b.ot) continue;
        nt.add((b.name, b.chapterCount, i < 66,
            bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.jpg'));
      }
      screen = V3Books(
        layout: 'list',
        sub: '${nt.length} سفرًا · العهد الجديد',
        books: nt.take(6).toList(),
      );
    });
    await shoot(t, screen, 'books_list');
  });

  testWidgets('reader', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await Bible.load();
      final b = Bible.books[42]; // إنجيل يوحنا
      final ch = b.chapters[7]; // الأصحاح 8
      screen = V3Reader(
        book: b.name,
        chapter: 8,
        chapters: b.chapterCount,
        verses: ch.take(6).toList(),
      );
    });
    await shoot(t, screen, 'reader');
  });

  testWidgets('search', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await Bible.load();
      final hits = Bible.search('نور', limit: 40);
      screen = V3Search(
        query: 'نور',
        total: hits.length,
        hits: [
          for (final h in hits.take(6))
            (Bible.books[h.book].name, h.chapter, h.verse, h.text),
        ],
      );
    });
    await shoot(t, screen, 'search');
  });
  testWidgets('mangalia', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      final rows = <(IconData, String, String, int, bool)>[];
      for (final m in ContentRegistry.modules) {
        if (m.id == 'agpeya') continue;
        rows.add((m.icon, m.title, m.subtitle, m.entries.length,
            m.entries.any((e) => e.hasText)));
      }
      screen = V3Mangalia(rows: rows);
    });
    await shoot(t, screen, 'mangalia');
  });

  testWidgets('more', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      screen = V3More(
        bookmarkCount: AppState.bookmarks.length,
        todayMinutes: ListenStats.todayMinutes(),
      );
    });
    await shoot(t, screen, 'more');
  });

  testWidgets('settings', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      final fs = AppState.fontScale.value;
      final bg = AppState.bgById(AppState.bgId.value);
      screen = V3Settings(
        fontStep: fs < 0.95 ? 0 : (fs > 1.05 ? 2 : 1),
        fontId: AppState.fontFamily.value,
        tashkeel: AppState.tashkeel.value,
        focusMode: AppState.focusMode.value,
        paraMode: AppState.paraMode.value,
        bgName: bg?.label ?? AppState.bgId.value,
      );
    });
    await shoot(t, screen, 'settings');
  });

  testWidgets('about', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      var version = '';
      try {
        final pub = File('pubspec.yaml').readAsStringSync();
        version = RegExp(r'^version:\s*(\S+)', multiLine: true).firstMatch(pub)?.group(1) ?? '';
      } catch (_) {}
      screen = V3About(
        version: version,
      );
    });
    await shoot(t, screen, 'about');
  });

  testWidgets('bookmarks', (t) async {
    late Widget screen;
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      screen = V3Bookmarks(items: [
        for (final b in AppState.bookmarks.reversed) (b, 'محفوظ'),
      ]);
    });
    await shoot(t, screen, 'bookmarks');
  });

  testWidgets('stats', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      screen = V3Stats(
        todayMinutes: ListenStats.todayMinutes(),
        totalHours: ListenStats.totalHours(),
        streakDays: ListenStats.streakDays(),
        readChapters: AppState.readChapters.length,
        totalChapters: Bible.books.fold<int>(0, (s, b) => s + b.chapterCount),
      );
    });
    await shoot(t, screen, 'stats');
  });

  testWidgets('plan', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await Bible.load();
      Plans.build();
      screen = V3Plan(plans: [
        for (final p in Plans.all) (p.title, p.subtitle, p.total),
      ]);
    });
    await shoot(t, screen, 'plan');
  });

  testWidgets('player', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await Bible.load();
      screen = V3Player(
        title: 'إنجيل يوحنا — الأصحاح 8',
        sub: 'برسوم القمص إسحق',
        nowPos: '08:24',
        totalPos: '19:09',
        progress: 504 / 1149,
        speed: '1.0',
        queue: const [
          ('إنجيل يوحنا — الأصحاح 9', '12:10', true),
          ('إنجيل يوحنا — الأصحاح 10', '11:48', false),
          ('إنجيل يوحنا — الأصحاح 11', '16:49', false),
        ],
      );
    });
    await shoot(t, screen, 'player');
  });
  testWidgets('chapters', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      final bi = Bible.books.indexWhere((b) => b.name.contains('يوحنا'));
      final book = Bible.books[bi];
      final read = <int>{
        for (var c = 1; c <= book.chapterCount; c++)
          if (AppState.isRead(bi, c)) c
      };
      screen = V3Chapters(bookName: book.name, chapterCount: book.chapterCount, read: read);
    });
    await shoot(t, screen, 'chapters');
  });

  testWidgets('module', (t) async {
    late Widget screen;
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      final m = ContentRegistry.byId('khulagy');
      screen = V3Module(
        title: m.title,
        sub: m.subtitle,
        icon: m.icon,
        rows: [for (final e in m.entries) (e.title, e.subtitle ?? '', e.hasText)],
      );
    });
    await shoot(t, screen, 'module');
  });

  testWidgets('psalmody', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      final m = ContentRegistry.byId('psalmody');
      final cats = <(String, int, IconData)>[
        for (final c in m.categories)
          (c.title, m.entries.where((e) => e.category == c.id).length,
              kPsalmodyCategoryIcon[c.id] ?? Icons.music_note),
      ];
      screen = V3Psalmody(cats: cats);
    });
    await shoot(t, screen, 'psalmody');
  });

  testWidgets('synaxarium', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      final d = await DailyReadingsStore.forDate(DateTime(2026, 12, 16));
      screen = V3Synaxarium(
        datePill: d == null ? '' : d.coptic.replaceAll(' 1743', ''),
        memorials: d?.synaxariumMemorials ?? const [],
        entries: d?.synaxariumEntries ?? const [],
      );
    });
    await shoot(t, screen, 'synaxarium');
  });

  testWidgets('commentary', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      final all = await Commentary.chapter(42, 8);
      // الرندر بياخد قطع الآيات الحقيقية (v>0) مش المقدمات
      final segs = all.where((s) => s.v > 0).take(3).toList();
      // ignore: avoid_print
      print('commentary verses: ${all.map((s) => s.v).take(12).toList()}');
      screen = V3Commentary(
        ref: 'يوحنا 8',
        author: Commentary.has(42) ? 'تفسير القمص تادرس يعقوب ملطي' : '',
        segments: [for (final s in segs.take(3)) (s.v, s.p.join(' '))],
      );
    });
    await shoot(t, screen, 'commentary');
  });

  testWidgets('highlights', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      // للعرض: نعلّم آيات حقيقية من النص عشان تبان حالة القائمة
      Highlights.set(['42:8:12', '19:23:1', '42:14:6'], 'cyan');
      Highlights.load();
      final items = <(String, String, Color)>[];
      for (final k in Highlights.map.value.keys) {
        final p = k.split(':').map(int.parse).toList();
        final b = Bible.books[p[0]];
        final text = b.chapters[p[1] - 1][p[2] - 1];
        items.add(('${b.name} ${p[1]}:${p[2]}', text, kHighlightColors['cyan']!));
      }
      screen = V3Highlights(items: items);
    });
    await shoot(t, screen, 'highlights');
  });

  testWidgets('progress', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      var total = 0;
      for (final b in Bible.books) {
        total += b.chapterCount;
      }
      final rows = <(String, int, int, String)>[];
      for (var i = 0; i < Bible.books.length && rows.length < 6; i++) {
        final b = Bible.books[i];
        if (b.ot) continue;
        rows.add((b.name, AppState.readCountInBook(i), b.chapterCount,
            bookHeaderAsset(b.name) ?? 'assets/headers/hdr_bible.jpg'));
      }
      screen = V3Progress(
        readChapters: AppState.readChapters.length,
        totalChapters: total,
        books: rows,
      );
    });
    await shoot(t, screen, 'progress');
  });

  testWidgets('liturgy', (t) async {
    late Widget screen;
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      final raw = await rootBundle.loadString('assets/local_content/khulagy.json');
      final root = jsonDecode(raw) as Map<String, dynamic>;
      final e = (root['entries'] as Map<String, dynamic>)['kh-basil'] as Map<String, dynamic>;
      final secs = (e['sections'] as List).cast<Map<String, dynamic>>();
      screen = V3Liturgy(
        title: e['title'] as String,
        sub: 'للقديس باسيليوس الكبير',
        parts: [
          for (final s in secs)
            ((s['t'] as String?) ?? '', ((s['p'] as List?) ?? const []).isEmpty
                ? ''
                : (s['p'] as List).first as String)
        ],
      );
    });
    await shoot(t, screen, 'liturgy');
  });

  testWidgets('setup', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      final bg = AppState.bgById(AppState.bgId.value);
      var amb = 'بدون صوت';
      for (final a in AppState.ambients) {
        if (a.id == AppState.ambientId.value) amb = a.label;
      }
      final tr = tracks.firstWhere((x) => x.bookName != null);
      screen = V3Setup(
        bgLabel: bg?.label ?? AppState.bgId.value,
        bgAsset: bg?.asset,
        bgIsVideo: bg?.video != null,
        ambientLabel: amb,
        readerLabel: tr.subtitle,
        willReadLabel: '${tr.bookName} ${tr.chapter ?? 1}',
        fontPercent: (AppState.fontScale.value * 100).round(),
      );
    });
    await shoot(t, screen, 'setup');
  });

  testWidgets('settings_live', (t) async {
    await shoot(t, const SettingsNxScreen(), 'settings_live');
  });

  testWidgets('live_home', (t) async {
    await shoot(t, const V3HomePage(), 'live_home');
  });

  testWidgets('live_agpeya', (t) async {
    await shoot(t, const V3AgpeyaPage(), 'live_agpeya');
  });

  // كل ساعات الأجبية (بما فيها الستار ونصف الليل ٢ و٣) + القارئ المختار.
  testWidgets('agpeya_all_hours', (t) async {
    await shoot(t, const V3AgpeyaPage(startHour: 7), 'agpeya_all_hours');
  });

  // الهوم: آية اليوم الحقيقية (مش يوحنا ٨ ثابت) و«استمع» بيفتح نفس الآية.
  testWidgets('live_home', (t) async {
    await shoot(t, const V3HomePage(), 'live_home');
  });

  // «المزيد ← الآيات الملونة» لازم يعرض التلوين المحفوظ فعلاً.
  testWidgets('highlights_list', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({
      'highlights_v1': jsonEncode({'42:3:16': 'cyan', '1:1:1': 'indigo'}),
    });
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      Highlights.load();
      await t.pumpWidget(host(const V3MorePage()));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await t.pump(const Duration(milliseconds: 250));
    await t.tap(find.text('الآيات الملونة'));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 400));
    t.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/highlights_list.png'));
  });

  // صف في شاشة الأجبية بيفتح بنده هو (مش العنصر المختار في الشريط).
  testWidgets('agpeya_row_open', (t) async {
    await shoot(t,
        const V3AgpeyaReadPage(
            entryId: 'agpeya-terce', title: 'صلاة الساعة الثالثة', startSection: 3),
        'agpeya_row_open');
  });

  // الأجبية: الجزء الواقف عليه المستخدم ليه بداية غير الصفر، والمشغّل بيحترمها.
  test('agpeya_start_target', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await AppState.init();
    await AgpeyaTimings.load();
    final secs = (await AgpeyaContent.sections('agpeya-terce'))!;
    expect(secs.length, greaterThan(6));
    // مدة حقيقية تقريبية للساعة (٢٠ دقيقة) — الحساب التناسبي مع طول النص.
    final starts = AgpeyaTimings.estimateStarts(
        [for (final s in secs) s.paragraphs.join().length], 20 * 60 * 1000);
    expect(starts, isNotNull);
    // الجزء السادس (اللي المستخدم واقف عليه) بعيد عن أول الصلاة.
    // ignore: avoid_print
    print('STARTS=${starts!.take(9).toList()}');
    expect(starts[5], greaterThan(60000));
    // المشغّل بيبدأ من الطلب لو الطلب جوه المدة.
    expect(
        agpeyaPlayTarget(
            saved: 0, offset: 0, total: 20 * 60 * 1000, requested: starts[5]),
        starts[5]);
    // من غير طلب: بيرجع للمحفوظ (السلوك القديم).
    expect(agpeyaPlayTarget(saved: 0, offset: 0, total: 20 * 60 * 1000), 0);
  });

  // فتح القارئ على آية جاية من نتيجة بحث (يوحنا ٨:٣١).
  testWidgets('reader_verse_jump', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 8, startVerse: 31),
        'reader_verse_jump',
        extraPumps: 60);
  });

  testWidgets('real_reader_open', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 8),
        'real_reader_open',
        extraPumps: 40);
  });

  testWidgets('real_reader_options', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 8),
        'real_reader_options',
        extraPumps: 40,
        tap: 'خيارات',
        waitMs: 900);
  });

  testWidgets('real_reader_longpress', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 8),
        'real_reader_longpress',
        extraPumps: 40,
        longPressAt: const Offset(180, 430));
  });

  testWidgets('live_readings', (t) async {
    await shoot(t, const V3ReadingsPage(), 'live_readings');
  });

  testWidgets('refcheck', (t) async {
    final raws = <String>[
      'مزامير 32 : 11 , 6',
      'مزامير 33 : 1 , 12',
      'لوقا 22 : 24 - 30',
      'مزامير 92 : 10 , 14 , 15',
      'اعمال 17 : 16 - 34',
    ];
    final screen = Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: const Color(0xFF040A17),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final r in raws) ...[
            Text('RAW  $r',
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 17, color: Color(0xFF9FB2CC))),
            Text('FMT  ${formatRef(r)}',
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 17, color: Color(0xFFFFFFFF))),
            const SizedBox(height: 10),
          ],
        ]),
      ),
    );
    await shoot(t, screen, 'refcheck');
  });

  testWidgets('live_books', (t) async {
    await shoot(t, const V3BooksPage(), 'live_books');
  });

  testWidgets('live_mangalia', (t) async {
    await shoot(t, const V3MangaliaPage(), 'live_mangalia');
  });

  testWidgets('live_more', (t) async {
    await shoot(t, const V3MorePage(), 'live_more');
  });

  testWidgets('live_bookmarks', (t) async {
    await shoot(t, const V3BookmarksPage(), 'live_bookmarks');
  });

  testWidgets('live_stats', (t) async {
    await shoot(t, const V3StatsPage(), 'live_stats');
  });

  testWidgets('live_settings', (t) async {
    await shoot(t, const V3SettingsPage(), 'live_settings');
  });

  testWidgets('debug_underline', (t) async {
    final screen = Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: const Color(0xFF07080A),
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('أ الوزن', style: V3.ui(13, FontWeight.w500, V3.ink)),
          const SizedBox(height: 10),
          AnimatedBuilder(
            animation: Listenable.merge([AppState.fontScale]),
            builder: (c, _) => Text('ب الوزن', style: V3.ui(13, FontWeight.w500, V3.ink)),
          ),
          const SizedBox(height: 10),
          V3Pressable(
            onTap: () {},
            builder: (p) => Container(
              height: 34,
              alignment: Alignment.center,
              decoration: V3Claude.shell(radius: 17, pressed: p),
              child: Text('ج الوزن', style: V3.ui(13, FontWeight.w500, V3.ink)),
            ),
          ),
          const SizedBox(height: 10),
          Text('د الوزن', style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.white)),
        ]),
      ),
    );
    await shoot(t, screen, 'debug_underline');
  });

  // عدّاد كِيريي إِيليسونُ: ٤١ في الأول، وآخر سطر على ٢ بعد ١٣ ضغطة.
  testWidgets('kyrie_counter', (t) async {
    await shoot(
        t,
        const V3AgpeyaReadPage(
            entryId: 'agpeya-prime', title: 'صلاة باكر', startSection: 33),
        'kyrie_41',
        scrollBy: 300);
  });

  testWidgets('kyrie_counter_end', (t) async {
    await shoot(
        t,
        const V3AgpeyaReadPage(
            entryId: 'agpeya-prime', title: 'صلاة باكر', startSection: 33),
        'kyrie_2',
        tapKey: const ValueKey('kyrie_counter'),
        tapTimes: 13,
        scrollBy: 300);
  });

  // طريقة العرض: نص كامل / تركيز / فقرة — من نفس ودجت القارئ الحقيقي.
  ScrollController? _modeCtl;
  Map<int, GlobalKey> _modeKeys = {};
  Widget _readerMode(int mode, int active) {
    final vs = Bible.books[42].chapters[7];
    final keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    _modeCtl = ScrollController();
    _modeKeys = keys;
    return V3Reader(
      controller: _modeCtl,
      verseKeys: keys,
      book: 'يوحنا',
      chapter: 8,
      chapters: 21,
      verses: vs,
      mode: mode,
      activeVerse: active,
      playing: true,
      nowPos: '02:41',
      totalPos: '06:08',
      progress: 0.44,
      voices: const ['د. عادل نصحي', 'برسوم القمص إسحق', 'الكتاب المقدس الدرامي', 'الترجمة العربية الجديدة'],
      voice: 'الترجمة العربية الجديدة',
      navActive: 1,
    );
  }

  Widget _modeReader(int mode, int active, Map<int, GlobalKey> keys,
          ScrollController ctl) {
    final vs = Bible.books[42].chapters[7];
    return V3Reader(
      controller: ctl,
      verseKeys: keys,
      book: 'يوحنا',
      chapter: 8,
      chapters: 21,
      verses: vs,
      mode: mode,
      activeVerse: active,
      playing: true,
      nowPos: '02:41',
      totalPos: '06:08',
      progress: 0.44,
      voices: const [
        'د. عادل نصحي',
        'برسوم القمص إسحق',
        'الكتاب المقدس الدرامي',
        'الترجمة العربية الجديدة'
      ],
      voice: 'الترجمة العربية الجديدة',
      navActive: 1,
    );
  }

  testWidgets('mode_full', (t) async {
    // وضع «نص كامل»: الآية اللي بتتقرأ مظللة وثابتة في نص الشاشة.
    // الرندر بياخد إزاحة التمرير اللي كود القارئ نفسه بيحسبها، وبيبدأ بيها
    // من أول فريم (الـgolden بيلتقط أول فريم، فالتمرير اللي بعد الفريم مش بيظهر).
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      final vs = Bible.books[42].chapters[7];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl1 = ScrollController();
    await shoot(t, _modeReader(0, 6, keys, ctl1), 'mode_full_calc', settleMs: 700);
    final off = ctl1.offset;
    // ignore: avoid_print
    print('AUTO CENTER OFFSET=$off');
    final keys2 = {for (final k in keys.keys) k: GlobalKey()};
    final ctl2 = ScrollController(initialScrollOffset: off);
    await shoot(t, _modeReader(0, 6, keys2, ctl2), 'mode_full', settleMs: 700);
  });

  testWidgets('mode_focus', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await Bible.load();
      screen = _readerMode(1, 6);
    });
    await shoot(t, screen, 'mode_focus', settleMs: 700, extraPumps: 10);
  });

  testWidgets('mode_para', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await Bible.load();
      screen = _readerMode(2, 6);
    });
    await shoot(t, screen, 'mode_para', settleMs: 700, extraPumps: 10);
  });

  Widget _phoneReader(int mode, int active, Map<int, GlobalKey> keys,
      ScrollController ctl, {int? selected}) {
    final vs = Bible.books[39].chapters[0];
    return V3Reader(
      controller: ctl,
      verseKeys: keys,
      book: 'متى',
      chapter: 1,
      chapters: 28,
      verses: vs,
      mode: mode,
      activeVerse: active,
      selectedVerse: selected,
      playing: true,
      nowPos: '00:08',
      totalPos: '03:33',
      progress: 0.04,
      voices: const [
        'د. عادل نصحي',
        'برسوم القمص إسحق',
        'الكتاب المقدس الدرامي',
        'الترجمة العربية الجديدة'
      ],
      voice: 'د. عادل نصحي',
      navActive: 1,
    );
  }

  testWidgets('phone_verse1', (t) async {
    // نفس حالة موبايل ماركو: متى ١، آية ١ شغالة (٠٠:٠٨ / ٠٣:٣٣) ومختارة.
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      // ignore: avoid_print
      print('BOOK39=${Bible.books[39].name}');
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl1 = ScrollController();
    await shoot(t, _phoneReader(0, 0, keys, ctl1, selected: 1), 'phone_calc',
        settleMs: 700);
    // ignore: avoid_print
    print('OFFSET_FULL=${ctl1.offset}');
    final keys2 = {for (final k in keys.keys) k: GlobalKey()};
    final ctl2 = ScrollController(initialScrollOffset: ctl1.offset);
    await shoot(t, _phoneReader(0, 0, keys2, ctl2, selected: 1), 'phone_full',
        settleMs: 700);
    final r1 = keys2[1]!.currentContext!.findRenderObject() as RenderBox;
    final r3 = keys2[3]!.currentContext!.findRenderObject() as RenderBox;
    // ignore: avoid_print
    print('FULL v1.top=${r1.localToGlobal(Offset.zero).dy.toStringAsFixed(1)} '
        'v1.h=${r1.size.height.toStringAsFixed(1)} '
        'v3.bottom=${(r3.localToGlobal(Offset.zero).dy + r3.size.height).toStringAsFixed(1)}');

    late Map<int, GlobalKey> fk;
    await t.runAsync(() async {
      final vs = Bible.books[39].chapters[0];
      fk = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final fc = ScrollController();
    await shoot(t, _phoneReader(1, 0, fk, fc, selected: 1), 'phone_focus',
        settleMs: 700, extraPumps: 10);
    final f1 = fk[1]!.currentContext!.findRenderObject() as RenderBox;
    final f3 = fk[3]!.currentContext!.findRenderObject() as RenderBox;
    // ignore: avoid_print
    print('FOCUS v1.top=${f1.localToGlobal(Offset.zero).dy.toStringAsFixed(1)} '
        'v3.bottom=${(f3.localToGlobal(Offset.zero).dy + f3.size.height).toStringAsFixed(1)}');
  });

  testWidgets('settings_modes', (t) async {
    await shoot(t, const V3SettingsPage(), 'settings_modes',
        setup: () async => AppState.setDisplayMode(0));
  });

  testWidgets('live_agpeya_read', (t) async {
    await shoot(
        t,
        const V3AgpeyaReadPage(
            entryId: 'agpeya-sext', title: 'صلاة الساعة السادسة'),
        'live_agpeya_read');
  });

  testWidgets('header_codepoints', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3AgpeyaPage()));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    for (final e in find.byType(Text).evaluate()) {
      final d = (e.widget as Text).data ?? '';
      if (d.contains('السواعي')) {
        final cps = d.runes.map((r) => 'U+${r.toRadixString(16).toUpperCase().padLeft(4, "0")}').join(' ');
        print('DISPLAYED: $d');
        print('CODEPOINTS: $cps');
      }
    }
    final same = Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: const Color(0xFF040A17),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final fam in ['Cairo', 'Naskh', 'Amiri'])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text('الأجبية — صلوات السواعي',
                  style: TextStyle(fontFamily: fam, fontSize: 22, color: Colors.white)),
            ),
        ]),
      ),
    );
    await t.pumpWidget(host(same));
    await t.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/header_fonts.png'));
  });

  testWidgets('live_agpeya_playing', (t) async {
    final rows = <(String, String, int)>[
      ('المزمور ٥٠', 'ارحمني يا الله كعظيم رحمتك', 1),
      ('المزمور ٥١', 'لماذا تفتخر بالشر', 1),
      ('الإنجيل', 'متى ٦: ٩-١٥', 2),
      ('الطلبة', 'اللهم اجعلنا مستحقين', 2),
      ('التقديس', 'قدوس قدوس قدوس', 2),
    ];
    await shoot(
        t,
        V3Agpeya(
          hours: ['باكر', 'الثالثة', 'السادسة', 'التاسعة', 'الغروب', 'النوم', 'نصف الليل'],
          selectedHour: 2,
          hourTitle: 'صلاة الساعة السادسة',
          hourSub: 'تذكار حلول الروح القدس',
          fullDuration: '\u206672:12\u2069',
          rows: rows,
          playing: true,
          nowPos: '25:11',
          totalPos: '72:12',
          progress: 0.35,
          navActive: 2,
        ),
        'live_agpeya_playing');
  });

  testWidgets('live_agpeya_nowlast', (t) async {
    final rows = <(String, String, int)>[
      ('المزمور ٥٠', 'ارحمني يا الله كعظيم رحمتك', 1),
      ('المزمور ٥١', 'لماذا تفتخر بالشر', 1),
      ('الإنجيل', 'متى ٦: ٩-١٥', 2),
      ('الطلبة', 'اللهم اجعلنا مستحقين', 2),
      ('التقديس', 'قدوس قدوس قدوس', 2),
    ];
    await shoot(
        t,
        V3Agpeya(
          hours: ['باكر', 'الثالثة', 'السادسة', 'التاسعة', 'الغروب', 'النوم', 'نصف الليل'],
          selectedHour: 4,
          hourTitle: 'صلاة الغروب',
          hourSub: 'تذكار تقديم السيد للمساء',
          hourBadges: const ['دلوقتي', 'آخر ما فتحت'],
          hourNote: 'تسجيل واحد بيبدأ بالغروب وبعده النوم',
          fullDuration: '\u206672:12\u2069',
          rows: rows,
          playing: false,
          navActive: 2,
        ),
        'live_agpeya_nowlast');
  });

  testWidgets('live_books_shapes', (t) async {
    for (final l in ['compact', 'grid', 'squares', 'list']) {
      await shoot(t, const V3BooksPage(), 'live_books_$l', setup: () async {
        AppState.setBooksLayout(l);
      });
    }
  });

  testWidgets('live_font_sheet', (t) async {
    await shoot(t, const V3FontSheet(), 'live_font_sheet');
  });

  testWidgets('live_plan', (t) async {
    await shoot(t, const V3PlanPage(), 'live_plan');
  });

  testWidgets('live_about', (t) async {
    await shoot(t, const V3AboutPage(), 'live_about');
  });

  testWidgets('live_module', (t) async {
    await shoot(t, V3ModulePage(module: ContentRegistry.byId('khulagy')), 'live_module');
  });

  testWidgets('settings_actions', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3SettingsPage()));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    await t.tap(find.text('أميري'));
    await t.pump();
    expect(AppState.fontFamily.value, 'amiri', reason: 'زر خط النص لازم يغيّر الخط');
    await t.tap(find.text('كبير'));
    await t.pump();
    expect(AppState.fontScale.value, greaterThan(1.0),
        reason: 'خطوة حجم الخط «كبير» لازم تكبّر النص');
    final before = AppState.tashkeel.value;
    await t.tap(find.text('تشكيل النص العربي'));
    await t.pump();
    expect(AppState.tashkeel.value, !before,
        reason: 'مفتاح التشكيل لازم يقلب الحالة');
  });

  // ── التنقل السفلي: الضغط على تاب لازم يفتح شاشته ويعلّم عليها ──
  testWidgets('nav_tabs', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3HomePage()));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await t.pump(const Duration(milliseconds: 250));

    Future<void> tapNav(String label) async {
      // التنقل بيفتح شاشات بتحمّل من الأصول (زي الأجبية): بنسيب التحميل
      // يخلص في وقت حقيقي، وإلا بيفضل معلّق ويلخبط الاختبار اللي بعده.
      await t.runAsync(() async {
        await t.tap(find.descendant(
            of: find.byType(V3Nav), matching: find.text(label)));
        await t.pump();
        await Future<void>.delayed(const Duration(milliseconds: 700));
      });
      await t.pump(const Duration(milliseconds: 400));
    }

    await tapNav('الأجبية');
    expect(find.byType(V3AgpeyaPage), findsOneWidget,
        reason: 'تاب الأجبية لازم يفتح شاشة الأجبية');
    await tapNav('الكتاب المقدس');
    expect(find.byType(V3BooksPage), findsOneWidget,
        reason: 'تاب الكتاب المقدس لازم يفتح قائمة الأسفار');
    await tapNav('القراءات');
    expect(find.byType(V3ReadingsPage), findsOneWidget,
        reason: 'تاب القراءات لازم يفتح القراءات');
    await tapNav('الرئيسية');
    expect(find.byType(V3HomePage), findsOneWidget,
        reason: 'تاب الرئيسية لازم يرجع للرئيسية');
  });

  // ── القارئ: تغيير حجم/عائلة الخط في AppState لازم يبان في النص ──
  testWidgets('reader_font_reacts', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prevErr = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prevErr);
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('READER-ERR ${d.exceptionAsString()}');
    };
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3ReaderPage(bookIndex: 42, chapter: 8)));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();

    // نص الآية هو أطول RichText على الشاشة — مش عنوان الهيدر (خط ثابت).
    RichText longestRichText() {
      RichText? best;
      var bestLen = 0;
      for (final w in t.widgetList<RichText>(find.byType(RichText))) {
        final ts = w.text;
        if (ts is! TextSpan) continue;
        final n = (ts.text ?? '').length;
        if (n > bestLen) {
          bestLen = n;
          best = w;
        }
      }
      return best!;
    }

    TextStyle verseStyle() => (longestRichText().text as TextSpan).style!;

    final base = verseStyle();
    await t.runAsync(() async {
      AppState.setFontScale(1.25);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await t.pump();
    final bigger = verseStyle();
    expect(bigger.fontSize! > base.fontSize!, isTrue,
        reason: 'تكبير الخط في AppState لازم يكبّر نص القارئ فورًا');

    await t.runAsync(() async {
      AppState.setFontFamily('cairo');
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await t.pump();
    expect(verseStyle().fontFamily, 'Cairo',
        reason: 'تغيير عائلة الخط لازم يبان على نص القارئ');

    await t.runAsync(() async {
      AppState.setTashkeel(false);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await t.pump();
    final ts = (longestRichText().text as TextSpan);
    expect((ts.text ?? '').contains('\u064B') || (ts.text ?? '').contains('\u064F'),
        isFalse,
        reason: 'إطفاء التشكيل لازم يشيل الحركات من النص');
  });

  // كل شاشة في تست لوحدها، عشان أي عنصر ميت يتطبع باسم شاشته
  for (final e in _deadScreens.entries) {
    testWidgets('dead_${e.key}', (t) async {
      final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      m.setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
      m.setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = const Size(1080, 2340);
      t.view.devicePixelRatio = 3.0;
      final oldOnError = FlutterError.onError;
      FlutterError.onError = (d) {};
      await t.runAsync(() async {
        await loadFonts();
        await AppState.init();
        await Bible.load();
        await t.pumpWidget(host(e.value));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await t.pump();
      FlutterError.onError = oldOnError;
      final dead = _deadTappables(t);
      expect(dead, isEmpty, reason: '${e.key} :: عناصر بتتداس ومش موصولة: ${dead.join(" | ")}');
    });
  }

  testWidgets('audit_all', (t) async {
    final rows = <String>[];
    final padCount = <String, int>{};
    for (final e in _auditScreens.entries) {
      final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      m.setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
      m.setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = const Size(1080, 2340);
      t.view.devicePixelRatio = 3.0;
      final oldOnError = FlutterError.onError;
      FlutterError.onError = (d) {};
      await t.runAsync(() async {
        await loadFonts();
        await AppState.init();
        await Bible.load();
        await t.pumpWidget(host(e.value));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await t.pump();
      FlutterError.onError = oldOnError;

      final all = find
          .byWidgetPredicate((w) =>
              (w is GestureDetector &&
                  (w.onTap != null || w.onTapDown != null)) ||
              (w is InkWell && w.onTap != null) ||
              w is IconButton ||
              (w is V3Pressable && w.onTap != null) ||
              (w is V3Claude && w.onTap != null) ||
              (w is V3ClaudeRound && w.onTap != null) ||
              (w is V3SelectChip && w.onTap != null))
          .evaluate()
          .toList();

      // سيب الأبعد بس (V3Claude جواه V3Pressable جواه GestureDetector = عنصر واحد)
      final set = all.toSet();
      final outer = <Element>[];
      for (final el in all) {
        var nested = false;
        el.visitAncestorElements((a) {
          if (set.contains(a)) {
            nested = true;
            return false;
          }
          return true;
        });
        if (!nested) outer.add(el);
      }

      final missing = <String>[];
      for (final el in outer) {
        if (!_hasClaudeMaterial(el)) {
          missing.add('${el.widget.runtimeType}:${_label(el)}');
        }
      }
      final pads = _paddings(t);
      for (final x in pads) {
        padCount[x] = (padCount[x] ?? 0) + 1;
      }
      rows.add('SCREEN|${e.key}|${outer.length}|${outer.length - missing.length}|'
          '${missing.join(" , ")}|${pads.length}');
    }
    // ignore: avoid_print
    print('AUDIT_BEGIN');
    for (final r in rows) {
      // ignore: avoid_print
      print(r);
    }
    final entries = padCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (final x in entries) {
      // ignore: avoid_print
      print('PAD|${x.key}|${x.value}');
    }
    // ignore: avoid_print
    print('AUDIT_END');
  });

  testWidgets('agp_next_moves', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3AgpeyaReadPage(
          title: 'صلاة الساعة السادسة', entryId: 'agpeya-sext')));
      // الساعة بتتحمّل من الأصول؛ ٦٠٠ مللي مكانتش كفاية لما الجهاز مشغول.
      await Future<void>.delayed(const Duration(milliseconds: 2500));
    });
    await t.pump();
    String snap() {
      final texts = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data ?? '')
          .where((x) => x.contains('/'))
          .toList();
      final heads = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data ?? '')
          .where((x) => x.length > 3 && !x.contains('/'))
          .take(2)
          .toList();
      return '${texts.join("|")} :: ${heads.join(" / ")}';
    }
    // ignore: avoid_print
    print('AGP_BEFORE|${snap()}');
    final nx = find.text('التالي');
    // ignore: avoid_print
    print('AGP_NEXT_COUNT|${nx.evaluate().length}');
    await t.tap(nx.first, warnIfMissed: false);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    // ignore: avoid_print
    print('AGP_AFTER|${snap()}');
    final secs = await AgpeyaContent.sections('agpeya-sext') ?? const [];
    for (var i = 0; i < secs.length && i < 8; i++) {
      // ignore: avoid_print
      print('SEC|$i|${secs[i].title}|${secs[i].paragraphs.length}|'
          '${secs[i].paragraphs.isEmpty ? "" : secs[i].paragraphs.first.substring(0, secs[i].paragraphs.first.length.clamp(0, 40))}');
    }
  });

  testWidgets('voice_fallback', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      // ماركو مختار نصحي، وبنفتح يوحنا ٢١ (نصحي مش متسجّل فيها)
      AppState.setBibleVoice('د. عادل نصحي');
      await t.pumpWidget(host(const V3ReaderPage(bookIndex: 42, chapter: 21)));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await t.pump();
    final notice = find.text('الصوت ده مش متاح للإصحاح ده').evaluate().length;
    final chips = find
        .byType(Text)
        .evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .where((x) => x.contains('الترجمة') || x.contains('نصحي') || x.contains('الدرامي'))
        .toList();
    // ignore: avoid_print
    print('FALLBACK_NOTICE|$notice|CHIPS|${chips.join(",")}');
  });

  testWidgets('live_search', (t) async {
    await shoot(t, const SearchNxScreen(initialQuery: 'المحبة'), 'live_search');
  });

  testWidgets('search_typing_works', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const SearchNxScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.enterText(find.byType(TextField), 'المحبة');
    await t.pump(const Duration(milliseconds: 400));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await t.pump();
    final cards = find.byType(NxGlassCard).evaluate().length;
    // ignore: avoid_print
    print('SEARCH_RESULTS|$cards');
  });

  testWidgets('version_matches_pubspec', (t) async {
    final pub = File('pubspec.yaml').readAsStringSync();
    final want = RegExp(r'^version:\s*([^+\s]+)', multiLine: true)
            .firstMatch(pub)
            ?.group(1) ??
        '';
    expect(kAppVersion, want,
        reason: 'kAppVersion في version.g.dart لازم يساوي نسخة pubspec');
  });

  testWidgets('live_reader', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 8), 'live_reader');
  });

  // وضع التركيز: النص في وسط الشاشة من غير أدوات ولا شريط أصحاحات،
  // والكارت شفاف عشان الخلفية تبان.
  testWidgets('reader_focus', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 8), 'reader_focus',
        setup: () async => AppState.setFocusMode(true));
    AppState.setFocusMode(false);
  });

  // زرار التنزيل في صفحة قراءة الأجبية (كان في القارئ بس).
  testWidgets('agpeya_read_download', (t) async {
    await shoot(
        t,
        const V3AgpeyaReadPage(
            entryId: 'agpeya-sext', title: 'صلاة الساعة السادسة'),
        'agpeya_read_download',
        settleMs: 900);
  });

  // زر تنزيل الأصحاح: بيبان للأصوات المستضافة (اللي ليها ملف أوفلاين).
  testWidgets('reader_download', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 8),
        'reader_download', setup: () async {
      AppState.setBibleVoice('د. عادل نصحي');
    });
    AppState.setBibleVoice('الترجمة العربية الجديدة');
  });

  // «فقرة واحدة في المرة»: فقرة في كل صفحة، والسحب بيقلّب.
  testWidgets('reader_para', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 8), 'reader_para',
        setup: () async => AppState.setParaMode(true));
    AppState.setParaMode(false);
  });

  testWidgets('live_pressed_demo', (t) async {
    await shoot(t, const V3BooksPage(), 'live_pressed_demo', setup: () async {
      V3Pressable.debugForcePressed = true;
    });
    V3Pressable.debugForcePressed = false;
  });

  testWidgets('live_reader_fallback', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 21),
        'live_reader_fallback', setup: () async {
      AppState.setBibleVoice('د. عادل نصحي');
    });
  });


  // ── اختيار آية بالضغط + شريط تلوين/تفسير/نسخ ──
  testWidgets('reader_verse_selected', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3ReaderPage(bookIndex: 42, chapter: 8)));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await t.pump(const Duration(milliseconds: 250));
    final verse =
        find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().contains('حَضَرَ')).first;
    await t.tap(verse);
    await t.pump(); // الأول يبني الحالة الجديدة، والتاني يخلّص أنيميشن التحديد
    await t.pump(const Duration(milliseconds: 320));
    t.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/reader_verse_selected.png'));
  });

  // ── آية ملونة محفوظة بترجع تبان لما تفتح الإصحاح تاني ──
  testWidgets('reader_highlighted', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({'highlights_v1': '{"42:8:2":"cyan"}'});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      Highlights.load();
      await t.pumpWidget(host(const V3ReaderPage(bookIndex: 42, chapter: 8)));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await t.pump(const Duration(milliseconds: 250));
    t.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/reader_highlighted.png'));
  });

  test('highlight_persists_across_restart', () async {
    SharedPreferences.setMockInitialValues({});
    await AppState.init();
    Highlights.set([Highlights.key(42, 8, 2)], 'violet');
    expect(Highlights.map.value['42:8:2'], 'violet');
    Highlights.map.value = {};
    Highlights.load();
    expect(Highlights.map.value['42:8:2'], 'violet',
        reason: 'التلوين لازم يرجع بعد ما التطبيق يقفل ويفتح');
    print('HIGHLIGHT_PERSIST|${Highlights.map.value['42:8:2']}');
  });

  testWidgets('highlight_sheet', (t) async {
    await shoot(
        t,
        Scaffold(
            backgroundColor: V3.ground,
            body: V3HighlightSheet(onPick: (_) {}, current: 'cyan')),
        'highlight_sheet');
  });

  testWidgets('commentary_sheet', (t) async {
    await shoot(
        t,
        const Scaffold(
            backgroundColor: V3.ground,
            body: V3CommentarySheet(bookIndex: 42, chapter: 8)),
        'commentary_sheet');
  });

  testWidgets('plan_days', (t) async {
    await shoot(
        t,
        Builder(builder: (_) {
          Plans.build();
          return V3PlanDaysPage(plan: Plans.all.first);
        }),
        'plan_days');
  });

  // ── أثر الكلاود: زرار «الخط» قبل اللمس وبعد الإطلاق (وميض ١٥٠ مللي) ──
  testWidgets('font_btn_before_after', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3ReaderPage(bookIndex: 42, chapter: 8)));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await t.pump(const Duration(milliseconds: 250));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/font_btn_before.png'));
    // ضغط على «الخط» وبعدين سحب بره (الشيت ما يتفتحش) — الهالة بتفضل بعد الإطلاق
    final c = t.getCenter(find.text('الخط'));
    final g = await t.startGesture(c);
    await t.pump(const Duration(milliseconds: 120));
    await g.moveBy(const Offset(0, 260));
    await g.up();
    await t.pump();
    // ٤٠ مللي بعد الإطلاق: الوميض لسه في قوته (بينطفي على ١٥٠ مللي)
    await t.pump(const Duration(milliseconds: 40));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/font_btn_after.png'));
  });

  testWidgets('bookmarks_three', (t) async {
    await shoot(t, const V3BookmarksPage(), 'bookmarks_three', setup: () async {
      AppState.bookmarks = ['التكوين 1', 'يوحنا 1', 'لوقا 1'];
    });
  });

  // ── شاشة الموديول القديمة على مادة كلود (بعد التحويل) ──
  testWidgets('module_screen_glass', (t) async {
    const mod = ContentModule(
      id: 'demo',
      title: 'السنكسار',
      subtitle: 'قصص القديسين',
      icon: Icons.auto_stories_rounded,
      status: ModuleStatus.listReady,
      searchable: false,
      categories: [],
      entries: [
        ContentEntry(
          id: 'demo-1',
          moduleId: 'demo',
          title: 'نياحة القديس أنبا مقار',
          subtitle: 'كيهك',
          category: 'سنكسار',
        ),
        ContentEntry(
          id: 'demo-2',
          moduleId: 'demo',
          title: 'استشهاد القديس مار مرقس',
          subtitle: 'بشنس',
          category: 'سنكسار',
        ),
      ],
    );
    // التطبيق كله RTL من main.dart — لازم نفس الاتجاه عشان الرندر يمثل الواقع.
    await shoot(
        t,
        const Directionality(
            textDirection: TextDirection.rtl, child: ModuleScreen(module: mod)),
        'module_screen_glass');
  });

  // ── صف عنصر المحتوى (EntryRow) على مادة كلود ──
  testWidgets('entry_rows_glass', (t) async {
    const rows = [
      ContentEntry(
          id: 'a', moduleId: 'demo', title: 'نياحة القديس أنبا مقار', subtitle: 'كيهك', category: 'سنكسار'),
      ContentEntry(
          id: 'b', moduleId: 'demo', title: 'استشهاد القديس مار مرقس', subtitle: 'بشنس', category: 'سنكسار'),
    ];
    await shoot(
        t,
        Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: V3.ground,
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  for (final e in rows)
                    EntryRow(entry: e, onTap: () {}),
                ],
              ),
            ),
          ),
        ),
        'entry_rows_glass');
  });

  testWidgets('splash', (t) async {
    await shoot(t, const V3Splash(), 'splash');
  });

  // شيت «قارئ الصلاة» بصور القراء (مفتوح بالدوس على زرار تغيير القارئ).
  testWidgets('agpeya_reader_sheet', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      final e = ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == 'agpeya-sext');
      await t.pumpWidget(host(EntryScreen(entry: e)));
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await t.pump(const Duration(milliseconds: 300));
    var btn = find.byIcon(Icons.record_voice_over_outlined);
    if (btn.evaluate().isEmpty) btn = find.text('اختار قارئ تاني');
    if (btn.evaluate().isEmpty) {
      print('SHEET|button not found');
    } else {
      await t.tap(btn.first, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 400));
      // صور القراء بتتحمّل لا متزامنة، فلازم وقت حقيقي عشان تظهر في الرندر.
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
      await t.pump(const Duration(milliseconds: 400));
    }
    t.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/agpeya_reader_sheet.png'));
    FlutterError.onError = prevOnError;
  });

  // القطمارس بواجهة v3.
  testWidgets('katameros_v3', (t) async {
    await shoot(t, const V3KatamerosPage(), 'katameros_v3', settleMs: 900);
  });

  // جزء فيه نص طويل من الإبصلمودية: لازم يتعرض كله (مش مقصوص).
  testWidgets('psalmody_long_section', (t) async {
    await shoot(t,
        const V3AgpeyaReadPage(
            entryId: 'ps-01', moduleId: 'psalmody', title: 'التسبحة السنوية', startSection: 10),
        'psalmody_long_section',
        settleMs: 1200);
  });

  // الإبصلمودية: مدخل الموديول بيفتح بواجهة v3 (مش الشاشة القديمة).
  testWidgets('module_psalmody_entry', (t) async {
    final m = ContentRegistry.byId('psalmody');
    await shoot(t,
        V3AgpeyaReadPage(entryId: m.entries.first.id, moduleId: 'psalmody', title: m.entries.first.title),
        'module_psalmody_entry',
        settleMs: 1200);
  });

  // المزمور كله متظلل أثناء التشغيل (نصحي مالوش توقيتات آية بآية).
  testWidgets('psalm_whole_highlight', (t) async {
    await shoot(
        t,
        Scaffold(
          backgroundColor: V3.ground,
          body: Builder(builder: (_) {
            final vs = Bible.books[18].chapters[22]; // مزمور ٢٣
            return V3Reader(
              book: 'المزامير',
              chapter: 23,
              chapters: 150,
              verses: vs,
              playing: true,
              allVersesActive: true,
              navActive: 1,
            );
          }),
        ),
        'psalm_whole_highlight');
  });

  // السنكسار: بيفتح بمدخلات اليوم الحقيقية (مش فاضي).
  testWidgets('synaxarium_page', (t) async {
    await shoot(t, const V3SynaxariumPage(), 'synaxarium_page', settleMs: 900);
  });

  // موديول «التقويم القبطي»: كان بيفتح فاضي، بقى يفتح شاشته الحقيقية.
  testWidgets('module_calendar', (t) async {
    await shoot(t, V3ModulePage(module: ContentRegistry.byId('calendar')),
        'module_calendar',
        settleMs: 700);
  });

  // اختيار القارئ قبل أول تشغيل: بيتحفظ ويظهر، مش بيرجع لبرسوم.
  testWidgets('agpeya_reader_before_play', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3AgpeyaPage()));
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await t.pump(const Duration(milliseconds: 300));
    // نفتح شيت القرّاء ونختار «بولس ملاك» قبل أي تشغيل.
    await t.tap(find.textContaining('القارئ:'), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 400));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('بولس ملاك').first, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 300));
    t.takeException();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('v3/agpeya_reader_before_play.png'));
  });

  // المسار الحقيقي: الرئيسية ← الكتاب ← متى ١ ← رجوع ← رجوع، والكارت لازم
  // يقول «متى» بدل «لسه ما بدأتش قراءة».
  // تسجيل القراءة لازم يحصل على التنقل جوه القارئ كمان، مش على الفتح بس،
  // وكارت «تابع القراءة» في الرئيسية لازم يعكس آخر موضع في نفس الجلسة.
  testWidgets('read_progress_nav', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3ReaderPage(bookIndex: 39, chapter: 1)));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await t.pump(const Duration(milliseconds: 200));
    // متى ١ اتسجّل بالفتح
    // ignore: avoid_print
    print('READ_OPEN 39:1=${AppState.isRead(39, 1)} last=${AppState.lastBook} ${AppState.lastChapter}');
    // التنقل لمتى ٢ من جوه القارئ
    await t.tap(find.text('2').first, warnIfMissed: false);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    // ignore: avoid_print
    print('READ_NAV 39:2=${AppState.isRead(39, 2)} last=${AppState.lastBook} ${AppState.lastChapter}');
    expect(AppState.isRead(39, 2), isTrue,
        reason: 'التنقل لمتى ٢ لازم يسجّل قراءة');
    // الرئيسية بعد الرجوع: الكارت يعرض آخر موضع
    await t.runAsync(() async {
      await t.pumpWidget(host(const V3HomePage()));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await t.pump(const Duration(milliseconds: 200));
    final cont = find.textContaining('متى');
    // ignore: avoid_print
    print('HOME_CONT=${cont.evaluate().length}');
    expect(cont, findsWidgets, reason: 'كارت تابع القراءة لازم يقول متى');
  });

  // كل مرجع في القطمارس لازم يتطابق مع سفر حقيقي (تطبيع + أسماء بديلة +
  // أرقام عربية). الاختبار بيقرا الملف نفسه ويعدّ.
  testWidgets('katameros_refs', (t) async {
    await t.runAsync(() async {
      await Bible.load();
    });
    final raw = await t.runAsync(
        () => rootBundle.loadString('assets/local_content/daily_readings.json'));
    final map = jsonDecode(raw!) as Map<String, dynamic>;
    var rows = 0, withRef = 0, ok = 0;
    final failed = <String>[];
    for (final d in (map['days'] as List)) {
      final day = d as Map<String, dynamic>;
      for (final sv in (day['services'] as List? ?? const [])) {
        for (final r in ((sv as Map<String, dynamic>)['readings'] as List? ?? const [])) {
          rows++;
          final ref = ((r as Map<String, dynamic>)['ref'] as String?) ?? '';
          if (ref.trim().isEmpty) continue;
          withRef++;
          if (Bible.parseRef(ref) != null) {
            ok++;
          } else if (failed.length < 10) {
            failed.add(ref);
          }
        }
      }
    }
    // ignore: avoid_print
    print('KAT_REFS rows=$rows withRef=$withRef ok=$ok fail=${withRef - ok}');
    // ignore: avoid_print
    if (failed.isNotEmpty) print('KAT_REFS_FAIL $failed');
    expect(ok, withRef, reason: 'كل مرجع في القطمارس لازم يفتح');
  });

  // تظليل الأجبية مع الصوت: الصفحة بتمشي على الجزء اللي الصوت واقف فيه،
  // والجزء ده بيتعلّم، وشريط الصوت بيبان تحت.
  testWidgets('agpeya_read_audio', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {};
    final p = AgpeyaPlayer.instance;
    addTearDown(() {
      p.playing.value = false;
      p.url.value = null;
      p.entryId.value = '';
      p.position.value = Duration.zero;
      p.duration.value = Duration.zero;
    });
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await AgpeyaTimings.load();
      await t.pumpWidget(host(const V3AgpeyaReadPage(
          entryId: 'agpeya-night2', title: 'نصف الليل — الخدمة الثانية')));
      await Future<void>.delayed(const Duration(milliseconds: 700));
    });
    await t.pump(const Duration(milliseconds: 300));
    // الصوت شغال في نفس الساعة على القارئ اللي ليه توقيتات مقاسة.
    final url = agpeyaUrlFor('بولس ملاك', 'agpeya-night2')!;
    // ignore: avoid_print
    p.readerName = 'بولس ملاك';
    p.url.value = url;
    p.entryId.value = 'agpeya-night2';
    p.duration.value = const Duration(minutes: 22);
    p.playing.value = true;
    p.position.value = const Duration(minutes: 7, seconds: 20);
    await t.pump(const Duration(milliseconds: 400));
    t.takeException();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('v3/agpeya_read_audio.png'));
  });

  // الإعدادات بتعكس الحالة: الضغط على «تشكيل النص» لازم يبان فورًا.
  testWidgets('settings_reacts', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {};
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await t.pumpWidget(host(const V3SettingsPage()));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('تشكيل النص العربي'), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 300));
    t.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/settings_reacts.png'));
  });

  // الأسفار الخمسة اللي كانت ناقصة: كل سفر بيفتح تفسير فعلي من جوّه التطبيق.
  for (final c in const [
    (35, 1, 1, 'comm_zephaniah'),   // صفنيا
    (51, 1, 1, 'comm_1thess'),      // تسالونيكي الأولى
    (60, 1, 1, 'comm_2peter'),      // بطرس الثانية
    (67, 1, 3, 'comm_judith'),      // يهوديت (بالعناوين → fallback)
    (69, 1, 1, 'comm_sirach'),      // يشوع بن سيراخ
  ]) {
    testWidgets(c.$4, (t) async {
      await shoot(
          t,
          Scaffold(
            backgroundColor: V3.ground,
            body: V3CommentarySheet(bookIndex: c.$1, chapter: c.$2, verse: c.$3),
          ),
          c.$4,
          settleMs: 1600);
    });
  }

  // التفسير لما المستخدم يدوس على آية: لازم تفسير الآية (الجزء اللي بيغطيها) بس.
  testWidgets('commentary_verse_only', (t) async {
    await shoot(
        t,
        const Scaffold(
          backgroundColor: V3.ground,
          body: V3CommentarySheet(bookIndex: 42, chapter: 8, verse: 4),
        ),
        'commentary_verse_only');
  });

  // اللاويين ٦: صوت نصحي لازم يظهر بعد ما اتضاف للإصحاحات المستضافة.
  testWidgets('live_reader_lev6', (t) async {
    await shoot(t, const V3ReaderPage(bookIndex: 2, chapter: 6), 'live_reader_lev6');
  });

  // إفكت الضغط (زجاج أبيض): زرار عادي وزرار مضغوط جنب بعض، وبعده شاشات
  // حقيقية في الحالتين.
  testWidgets('press_states', (t) async {
    // مقارنة مباشرة: نفس الزرار مرتين.
    await shoot(
        t,
        Scaffold(
          backgroundColor: V3.ground,
          body: Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final down in [false, true])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: V3Pressable(
                    forcePressed: down,
                    onTap: () {},
                    builder: (p) => Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      alignment: Alignment.center,
                      decoration: V3Claude.shell(radius: 22, pressed: p),
                      child: Text(down ? 'مضغوط' : 'عادي',
                          style: V3.ui(13, FontWeight.w700, V3.ink)),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        'press_demo');

    final screens = <String, Widget>{
      'home': const V3HomePage(),
      'reader': const V3ReaderPage(bookIndex: 42, chapter: 8),
      'agpeya': const V3AgpeyaPage(),
      'commentary': const Scaffold(
        backgroundColor: V3.ground,
        body: V3CommentarySheet(bookIndex: 42, chapter: 8, verse: 4),
      ),
      'settings': const V3SettingsPage(),
    };
    for (final e in screens.entries) {
      await shoot(t, e.value, 'press_${e.key}_normal', settleMs: 700);
    }
    // الرئيسية بكل عناصرها مضغوطة — بيان إن الإفكت على الكروت كمان.
    V3Pressable.debugForcePressed = true;
    await shoot(t, const V3HomePage(), 'press_home_down', settleMs: 700);
    V3Pressable.debugForcePressed = false;
  });

  // مقارنة مع صورة ماركو المرجعية: تلات أزرار pill بنفس النصوص والترتيب.
  testWidgets('ref_pills', (t) async {
    await shoot(
        t,
        Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final label in ['التكوين ١', 'يوحنا ١', 'لوقا ١'])
                  V3Claude(text: label, height: 44, fontSize: 13, onTap: () {}),
              ],
            ),
          ),
        ),
        'ref_pills');
  });

  // شيت الخط: ستة أنماط، كل واحد بخطه.
  testWidgets('font_sheet', (t) async {
    await shoot(
        t,
        const Scaffold(
          backgroundColor: V3.ground,
          body: V3FontSheet(),
        ),
        'font_sheet',
        settleMs: 900);
  });

  // شيتات القارئ: الحجم، الأصوات المحيطة، الخلفية.
  for (final e in [
    ('tool_size', 'sheet_size'),
    ('tool_ambient', 'sheet_ambient'),
    ('tool_bg', 'sheet_bg'),
  ]) {
    testWidgets('reader_sheet_${e.$2}', (t) async {
      await shoot(t, const V3ReaderPage(bookIndex: 42, chapter: 8), e.$2,
          settleMs: 900, tapKey: ValueKey(e.$1), waitMs: 900);
    });
  }

  // التفسير لأسفار مختلفة: لازم يفتح من غير استثناء.
  testWidgets('commentary_books_smoke', (t) async {
    for (final c in [
      (39, 5, 3), // متى
      (0, 1, 1), // التكوين
      (18, 23, 4), // مزامير
      (42, 8, 4), // يوحنا
      (44, 8, 4), // رومية
    ]) {
      await shoot(
          t,
          Scaffold(
            backgroundColor: V3.ground,
            body: V3CommentarySheet(
                bookIndex: c.$1, chapter: c.$2, verse: c.$3),
          ),
          'comm_smoke_${c.$1}_${c.$2}_${c.$3}');
    }
  });

  // رومية ٨: ٤ — التفسير هنا متقسّم بأرقام آيات، فلازم يعرض فقرة ٤ بس.
  testWidgets('commentary_verse_romans', (t) async {
    await shoot(
        t,
        const Scaffold(
          backgroundColor: V3.ground,
          body: V3CommentarySheet(bookIndex: 44, chapter: 8, verse: 4),
        ),
        'commentary_verse_romans');
  });

  // مزمور ٢٣: ٤ — نفس الفلتر على سفر تاني.
  testWidgets('commentary_verse_psalm', (t) async {
    await shoot(
        t,
        const Scaffold(
          backgroundColor: V3.ground,
          body: V3CommentarySheet(bookIndex: 18, chapter: 23, verse: 4),
        ),
        'commentary_verse_psalm');
  });
  testWidgets('real_books_ot', (t) async {
    // من غير أي علامة قراءة مزوّقة: الرندر على حالة القراءة الحقيقية.
    await shoot(t, const V3BooksPage(tab: 0), 'real_books_ot');
  });

  testWidgets('real_books_progress', (t) async {
    // صف «تقدمك في الكتاب» لوحده، ببيانات AppState الحقيقية (مفيش قراءة = 0%).
    late Widget screen;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      screen = Scaffold(
        backgroundColor: V3.ground,
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Align(
              alignment: Alignment.topCenter,
              child: V3BooksProgress(V3ReadProgress.fromAppState()),
            ),
          ),
        ),
      );
    });
    await shoot(t, screen, 'real_books_progress');
  });

  testWidgets('real_books_deutero', (t) async {
    await shoot(t, const V3BooksPage(tab: 2), 'real_books_deutero');
  });

  testWidgets('real_books_reader', (t) async {
    await shoot(t, const V3BooksPage(tab: 1), 'real_books_reader',
        tap: 'مرقس');
  });

  // ── المنجلية: الحالة الحالية لصلاة القنديل / اللقان / السجدة ──
  testWidgets('cur_qandil', (t) async {
    await shoot(
        t,
        const V3AgpeyaReadPage(
            entryId: 'kh-qandil', moduleId: 'khulagy', title: 'صلاة القنديل'),
        'cur_qandil');
  });

  testWidgets('cur_lakan', (t) async {
    await shoot(
        t,
        const LiturgyGroupScreen(title: 'صلوات اللقان', refs: [
          LiturgyRef.doc('لقان عيد الرسل', 'اللقانات الثلاثة', LiturgyContent.lakan, 0),
          LiturgyRef.doc('لقان خميس العهد', 'اللقانات الثلاثة', LiturgyContent.lakan, 1),
          LiturgyRef.doc('لقان عيد الغطاس', 'اللقانات الثلاثة', LiturgyContent.lakan, 2),
        ]),
        'cur_lakan');
  });

  // ── المنجلية بالشكل الجديد: قنديل / لقان / سجدة (ضغط حقيقي من شبكة المنجلية) ──
  testWidgets('new_qandil', (t) async {
    await shoot(t, const V3MangaliaPage(), 'new_qandil', tap: 'صلاة القنديل');
  });

  testWidgets('new_lakan', (t) async {
    await shoot(t, const V3MangaliaPage(), 'new_lakan', tap: 'صلوات اللقان');
  });

  testWidgets('new_sagda', (t) async {
    await shoot(t, const V3MangaliaPage(), 'new_sagda', tap: 'صلاة السجدة');
  });

  testWidgets('new_qandil_read', (t) async {
    // القارئ نفسه ببيانات حقيقية من الملف المحلي.
    late Widget screen;
    await t.runAsync(() async {
      final secs = docFromContent(
          await LocalContent.sections('khulagy', 'kh-qandil') ?? const []);
      screen = V3DocReadPage(title: 'صلاة القنديل', sections: secs);
    });
    await shoot(t, screen, 'new_qandil_read');
  });

  testWidgets('new_dallal', (t) async {
    await shoot(t, const V3MangaliaPage(), 'new_dallal',
        tap: 'دلل أسبوع الآلام');
  });

  testWidgets('new_ghodas', (t) async {
    await shoot(t, const V3MangaliaPage(), 'new_ghodas',
        tap: 'صلوات القداس', preScroll: 400);
  });

  testWidgets('new_settings', (t) async {
    await shoot(t, const V3SettingsPage(), 'new_settings');
  });

  testWidgets('new_settings_scroll', (t) async {
    await shoot(t, const V3SettingsPage(), 'new_settings_scroll',
        scrollBy: 900);
  });

  testWidgets('new_search', (t) async {
    // بحث حقيقي بمحرك التطبيق على كلمة «المسيح».
    await shoot(t, const V3SearchPage(initialQuery: 'المسيح'), 'new_search',
        settleMs: 1200);
  });

  testWidgets('new_qandil_row_opens', (t) async {
    // الضغط على صف جزء بيفتح القارئ فعلًا.
    await shoot(t, const V3MangaliaPage(), 'new_qandil_tap', tap: 'صلاة القنديل');
    await t.tap(find.textContaining('الكاثوليكون').first, warnIfMissed: false);
    await t.pump();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)));
    for (var k = 0; k < 6; k++) {
      await t.pump(const Duration(milliseconds: 120));
    }
    expect(find.byType(V3DocReadPage), findsOneWidget);
  });

  testWidgets('cur_sagda', (t) async {
    await shoot(
        t,
        const LiturgyDocScreen(title: 'صلاة السجدة', asset: LiturgyContent.sagda),
        'cur_sagda');
  });
}


// ─────────────── جردة: عناصر قابلة للضغط + مادة كلود + الحشو ───────────────
final _scale = <double>{0, 4, 8, 12, 16, 18, 20, 24};
final _seenPad = <String>{};

bool _hasClaudeMaterial(Element e) {
  // المادة بتحسب لو العنصر نفسه جواه مادة كلود، أو هو قاعد على سطح عليه مادة
  var found = false;
  var level = 0;
  Element? anc = e;
  while (!found && anc != null && level < 6) {
    Element? parent;
    anc.visitAncestorElements((a) {
      parent = a;
      return false;
    });
    anc = parent;
    if (anc == null) break;
    level++;
    final w = anc.widget;
    if ((w is DecoratedBox && w.decoration is V3ClaudeDeco) ||
        (w is Container && w.decoration is V3ClaudeDeco)) {
      found = true;
    }
  }
  if (found) return true;
  void walk(Element x) {
    if (found) return;
    final w = x.widget;
    if (w is DecoratedBox && w.decoration is V3ClaudeDeco) {
      found = true;
      return;
    }
    if (w is Container && w.decoration is V3ClaudeDeco) {
      found = true;
      return;
    }
    x.visitChildElements(walk);
  }

  e.visitChildElements(walk);
  return found;
}

String _label(Element e) {
  final bits = <String>[];
  void walk(Element x) {
    final w = x.widget;
    if (bits.length > 2) return;
    if (w is Text && (w.data ?? '').isNotEmpty) bits.add(w.data!);
    if (w is Icon && w.icon != null) bits.add('icon:${w.icon!.codePoint}');
    x.visitChildElements(walk);
  }

  e.visitChildElements(walk);
  final s = bits.join('/');
  return s.isEmpty ? e.widget.runtimeType.toString() : s;
}

/// أعمق عناصر الحشو الأفقي في الشجرة
List<String> _paddings(WidgetTester t) {
  final out = <String>[];
  for (final e in find.byType(Padding).evaluate()) {
    final p = (e.widget as Padding).padding;
    if (p is! EdgeInsets) continue;
    final l = p.left, r = p.right;
    if (l == 0 && r == 0) continue;
    if (!_scale.contains(l) || !_scale.contains(r)) {
      final tag = 'Padding(${l.toStringAsFixed(0)}/${r.toStringAsFixed(0)})';
      out.add(tag);
      if (!_seenPad.contains(tag) && _seenPad.length < 6) {
        _seenPad.add(tag);
        // ignore: avoid_print
        print('WHICH|$tag|${e.debugGetCreatorChain(5)}');
      }
    }
  }
  for (final e in find.byType(Container).evaluate()) {
    final w = e.widget as Container;
    final pad = w.padding;
    if (pad is! EdgeInsets) continue;
    final l = pad.left, r = pad.right;
    if (l == 0 && r == 0) continue;
    if (!_scale.contains(l) || !_scale.contains(r)) {
      final tag = 'Container(${l.toStringAsFixed(0)}/${r.toStringAsFixed(0)})';
      out.add(tag);
      if (!_seenPad.contains(tag) && _seenPad.length < 8) {
        _seenPad.add(tag);
        // ignore: avoid_print
        print('WHICH|$tag|${e.debugGetCreatorChain(5)}');
      }
    }
  }
  return out;
}

// ─────────────── كل عنصر قابل للضغط لازم يكون موصول ───────────────
final Map<String, Widget> _auditScreens = {
  'الرئيسية': const V3HomePage(),
  'الكتاب المقدس-قائمة': const V3BooksPage(),
  'الأجبية': const V3AgpeyaPage(),
  'قراءة الأجبية': const V3AgpeyaReadPage(title: 'صلاة الساعة السادسة', entryId: 'sixth'),
  'القراءات': const V3ReadingsPage(),
  'المزيد': const V3MorePage(),
  'الإعدادات': const V3SettingsPage(),
  'عن التطبيق': const V3AboutPage(),
  'العلامات': const V3BookmarksPage(),
  'الإحصائيات': const V3StatsPage(),
  'خطة القراءة': const V3PlanPage(),
  'القارئ': const V3ReaderPage(bookIndex: 42, chapter: 8),
  'المنجلية': const V3MangaliaPage(),
  'تقدّمي': const V3ProgressPage(),
  'شيت الخط': const V3FontSheet(),
};

final Map<String, Widget> _deadScreens = {
  'الرئيسية': const V3HomePage(),
  'الكتاب المقدس': const V3BooksPage(),
  'الأجبية': const V3AgpeyaPage(),
  'القراءات': const V3ReadingsPage(),
  'المزيد': const V3MorePage(),
  'الإعدادات': const V3SettingsPage(),
  'عن التطبيق': const V3AboutPage(),
  'العلامات': const V3BookmarksPage(),
  'الإحصائيات': const V3StatsPage(),
  'خطة القراءة': const V3PlanPage(),
  'القارئ': const V3ReaderPage(bookIndex: 42, chapter: 8),
  'المنجلية': const V3MangaliaPage(),
  'تقدّمي': const V3ProgressPage(),
};
// بيمشي على شجرة الشاشة وبيجمع أي عنصر شكله زرار وملوش onTap، ومعاه أقرب
// نص ظاهر عنده عشان الجردة تبقى مفهومة. لو فيه واحد، التست بيفشل.
List<String> _deadTappables(WidgetTester t) {
  final out = <String>[];


  String labelOf(Element e) {
    final texts = <String>[];
    void walk(Element x) {
      final w = x.widget;
      if (w is Text && (w.data ?? '').isNotEmpty) texts.add(w.data!);
      if (w is Icon && w.icon != null) texts.add('icon:${w.icon!.codePoint}');
      if (w is RichText) {
        final plain = w.text.toPlainText();
        if (plain.isNotEmpty) texts.add(plain);
      }
      x.visitChildElements(walk);
    }

    e.visitChildElements(walk);
    final anc = <String>[];
    e.visitAncestorElements((a) {
      if (anc.length < 6) anc.add(a.widget.runtimeType.toString());
      return anc.length < 6;
    });
    final s = '${texts.join(" · ")} @${anc.join("<")}';
    return s.length > 34 ? '${s.substring(0, 34)}…' : s;
  }

  void scan<T extends Widget>(String name, bool Function(T) dead) {
    for (final e in find.byType(T).evaluate()) {
      final w = e.widget as T;
      if (dead(w)) out.add('$name[${labelOf(e)}]');
    }
  }

  scan<GestureDetector>('GestureDetector',
      (w) => w.onTap == null && w.onTapDown == null && w.onLongPress == null);
  scan<InkWell>('InkWell', (w) => w.onTap == null && w.onTapDown == null);
  scan<V3Pressable>('V3Pressable', (w) => w.onTap == null);
  scan<V3Claude>('V3Claude', (w) => w.onTap == null);
  scan<V3SelectChip>('V3SelectChip', (w) => w.onTap == null);
  scan<V3ClaudeRound>('V3ClaudeRound', (w) => w.onTap == null);
  return out;
}
