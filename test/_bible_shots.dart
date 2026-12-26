import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/books_v3.dart';
import 'package:engilify/newui/v3/entries_v3.dart';
import 'package:engilify/newui/v3/font_sheet_v3.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
import 'package:engilify/newui/v3/reader_v3.dart';
import 'package:engilify/newui/v3/search_v3.dart';
import 'package:engilify/newui/v3/search_page_v3.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/verse_sheets_v3.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

Future<void> shot(WidgetTester t, String name, Widget screen,
    {String? tap, Offset? longPressAt, int settleMs = 1500}) async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = const Size(1080, 2340);
  t.view.devicePixelRatio = 3.0;
  t.view.padding = const FakeViewPadding(top: 72, bottom: 144);
  t.view.viewPadding = const FakeViewPadding(top: 72, bottom: 144);
  addTearDown(t.view.reset);
  final prev = FlutterError.onError;
  addTearDown(() => FlutterError.onError = prev);
  FlutterError.onError = (d) => print('WIDGET-ERROR: ${d.exception}');

  // ختم صغير في الركن: رقم الإصدار + أول ٧ حروف من الكوميت، عشان أي
  // رندر نعرف نثبت بيه إنه من الكود الحالي (طلب ماركو ٢٦/١٢).
  final ver = RegExp(r'^version:\s*([^\s+]+)', multiLine: true)
          .firstMatch(File('pubspec.yaml').readAsStringSync())
          ?.group(1) ??
      '?';
  final commit = (Process.runSync('git', ['rev-parse', '--short=7', 'HEAD'])
          .stdout
          .toString())
      .trim();
  final stamp = Positioned(
    left: 8,
    bottom: 8,
    child: Text('v$ver · $commit',
        style: const TextStyle(
            fontSize: 11, color: Color(0x99FFFFFF), height: 1)),
  );

  final key = GlobalKey();
  await t.runAsync(() async {
    await loadFonts();
    await AppState.init();
    await Bible.load();
    await t.pumpWidget(RepaintBoundary(
        key: key,
        child: Stack(children: [Positioned.fill(child: host(screen)), stamp])));
    await Future<void>.delayed(Duration(milliseconds: settleMs));
  });
  // أنيميشن الدخول المتدرّج محتاج وقت أطول من ١٢ نبضة، وإلا الكروت
  // بتتصوّر وهي لسه مضبّبة.
  for (var i = 0; i < 34; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
  if (tap != null) {
    await t.tap(find.text(tap).first, warnIfMissed: false);
    await t.pump();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 900)));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
  }
  if (longPressAt != null) {
    await t.longPressAt(longPressAt);
    await t.pump();
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 700)));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 80));
    }
  }
  t.takeException();
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final img = await boundary.toImage(pixelRatio: 3.0);
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
  print('SHOT $name ok');
}

List<(String, int, bool, String)> _nt() {
  final out = <(String, int, bool, String)>[];
  for (var i = 0; i < Bible.books.length; i++) {
    final b = Bible.books[i];
    if (b.ot) continue;
    out.add((b.name, b.chapterCount, i < 66, 'assets/headers/hdr_bible.jpg'));
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('books_grid', (t) async {
    late Widget s;
    await t.runAsync(() async {
      await Bible.load();
      final nt = _nt();
      s = V3Books(
          layout: 'grid', tab: 1, sub: '${nt.length} سفرًا · العهد الجديد',
          books: nt.take(9).toList());
    });
    await shot(t, 'bible_01_books_grid', s);
  });

  testWidgets('books_list', (t) async {
    late Widget s;
    await t.runAsync(() async {
      await Bible.load();
      final nt = _nt();
      s = V3Books(
          layout: 'list', tab: 1, sub: '${nt.length} سفرًا · العهد الجديد',
          books: nt.take(7).toList());
    });
    await shot(t, 'bible_02_books_list', s);
  });

  testWidgets('chapters', (t) async {
    late Widget s;
    await t.runAsync(() async {
      await Bible.load();
      final bi = Bible.books.indexWhere((b) => b.name.contains('يوحنا'));
      final b = Bible.books[bi];
      s = V3Chapters(
          bookName: b.name, chapterCount: b.chapterCount,
          read: <int>{1, 2, 3, 4, 5});
    });
    await shot(t, 'bible_03_chapters', s);
  });

  testWidgets('reader', (t) async {
    late Widget s;
    await t.runAsync(() async {
      await Bible.load();
      final b = Bible.books[42];
      final ch = b.chapters[7];
      s = V3Reader(
          book: b.name, chapter: 8, chapters: b.chapterCount,
          verses: ch.take(7).toList(), playing: false, activeVerse: -1);
    });
    await shot(t, 'bible_04_reader', s);
  });

  testWidgets('reader_playing', (t) async {
    late Widget s;
    await t.runAsync(() async {
      await Bible.load();
      final b = Bible.books[42];
      final ch = b.chapters[7];
      s = V3Reader(
          book: b.name, chapter: 8, chapters: b.chapterCount,
          verses: ch.take(7).toList(), playing: true,
          nowPos: '0:42', totalPos: '3:10', progress: 0.22, activeVerse: 2);
    });
    await shot(t, 'bible_05_reader_player', s);
  });

  testWidgets('search', (t) async {
    late Widget s;
    await t.runAsync(() async {
      await Bible.load();
      final hits = Bible.search('نور', limit: 40);
      s = V3Search(query: 'نور', total: hits.length, hits: [
        for (final h in hits.take(6))
          (Bible.books[h.book].name, h.chapter, h.verse, h.text),
      ]);
    });
    await shot(t, 'bible_06_search_results', s);
  });

  testWidgets('search_page', (t) async {
    await shot(t, 'bible_07_search_page', const V3SearchPage());
  });

  testWidgets('font_sheet', (t) async {
    await shot(t, 'bible_08_font_sheet',
        Scaffold(backgroundColor: V3.ground, body: const V3FontSheet()));
  });

  testWidgets('highlight_sheet', (t) async {
    await shot(
        t,
        'bible_09_highlight_sheet',
        Scaffold(
            backgroundColor: V3.ground,
            body: V3HighlightSheet(onPick: (_) {}, current: 'cyan')));
  });

  testWidgets('commentary_sheet', (t) async {
    await shot(
        t,
        'bible_10_commentary_sheet',
        const Scaffold(
            backgroundColor: V3.ground,
            body: V3CommentarySheet(bookIndex: 42, chapter: 8)));
  });

  testWidgets('options_sheet', (t) async {
    late Widget s;
    await t.runAsync(() async {
      await Bible.load();
      final ch = Bible.books[42].chapters[7];
      s = Scaffold(
          backgroundColor: V3.ground,
          body: V3OptionsSheet(
              bookIndex: 42, chapter: 8, verses: ch.take(7).toList()));
    });
    await shot(t, 'bible_11_options_sheet', s);
  });

  testWidgets('live_reader', (t) async {
    await shot(t, 'bible_12_reader_live',
        const V3ReaderPage(bookIndex: 42, chapter: 8), settleMs: 2200);
  });

  testWidgets('live_options', (t) async {
    await shot(t, 'bible_13_options_live',
        const V3ReaderPage(bookIndex: 42, chapter: 8),
        tap: 'خيارات', settleMs: 2200);
  });

  testWidgets('live_verse', (t) async {
    await shot(t, 'bible_14_verse_live',
        const V3ReaderPage(bookIndex: 42, chapter: 8),
        longPressAt: const Offset(180, 430), settleMs: 2200);
  });
}
