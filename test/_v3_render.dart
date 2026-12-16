import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/daily_readings.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/agpeya_v3.dart';
import 'package:engilify/newui/v3/readings_v3.dart';
import 'package:engilify/newui/v3/books_v3.dart';
import 'package:engilify/newui/v3/reader_v3.dart';
import 'package:engilify/newui/v3/search_v3.dart';
import 'final_test.dart' show host;

Future<void> loadFonts() async {
  for (final w in [400, 500, 600, 700, 800]) {
    final d = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    await (FontLoader('Cairo')..addFont(Future.value(d))).load();
  }
  final n = await rootBundle.load('assets/fonts/NotoNaskhArabic.ttf');
  await (FontLoader('Naskh')..addFont(Future.value(n))).load();
  try {
    final f = File('/home/sandbox/tc/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    final b = f.readAsBytesSync();
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(b.buffer)))).load();
  } catch (_) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shoot(WidgetTester tester, Widget screen, String name) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await tester.pumpWidget(host(screen));
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump(const Duration(milliseconds: 250));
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
      final rows = <(String, String)>[];
      for (final sv in d?.services ?? const <DailyService>[]) {
        for (final r in sv.readings) {
          rows.add((r.type, r.ref));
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
      final nt = <(String, int, bool)>[];
      for (var i = 0; i < Bible.books.length; i++) {
        final b = Bible.books[i];
        if (b.ot) continue;
        nt.add((b.name, b.chapterCount, i < 66));
      }
      screen = V3Books(
        sub: '${nt.length} سفرًا · العهد الجديد',
        books: nt.take(9).toList(),
      );
    });
    await shoot(t, screen, 'books');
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
}
