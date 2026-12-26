// رندرات «قبل/بعد» للتصميم (٢٥/١٢). PHASE=before أو after.
// مش بيتشحن في التطبيق.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/reader_images.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/newui/v3/player_bar_v3.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/library_v3.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/reader_v3.dart';
import 'package:engilify/newui/v3/search_page_v3.dart';
import 'package:engilify/newui/v3/verse_sheets_v3.dart';
import 'package:engilify/update_check.dart';
import 'package:engilify/newui/v3/more_v3.dart';
import '_sweep.dart' show loadFonts, tester_view;
import 'final_test.dart' show host;

final _phase = Platform.environment['PHASE'] ?? 'before';

Future<void> boot(WidgetTester t) async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
  await t.binding.setSurfaceSize(null);
  tester_view(t);
  FlutterError.onError = (d) {
    final s = d.exceptionAsString().split('\n').first;
    if (s.contains('MissingPluginException') ||
        s.contains('Timer is still pending')) {
      return;
    }
    // ignore: avoid_print
    print('WIDGET-ERROR[$_phase]: $s');
  };
  await t.runAsync(() async {
    await loadFonts();
    // بيانات نموذجية عشان شريط «إحصائياتك» يبان بأرقام حقيقية في الرندر.
    final rc = <String>[];
    for (var b = 0; b < 40; b++) {
      for (var c = 1; c <= 3; c++) {
        rc.add('$b:$c');
      }
    }
    final seeded = <String, Object>{'bg_v3': 'c-navy', 'readChapters': rc};
    for (var i = 0; i < 12; i++) {
      final d = DateTime.now().subtract(Duration(days: i));
      seeded['listen_${d.year.toString().padLeft(4, '0')}-'
              '${d.month.toString().padLeft(2, '0')}-'
              '${d.day.toString().padLeft(2, '0')}'] = 900.0;
    }
    SharedPreferences.setMockInitialValues(seeded);
    await AppState.init();
    AppState.setDisplayMode(0);
    await Bible.load();
  });
}

Future<void> snap(WidgetTester t, String name, Widget page,
    {int waitMs = 1600, double scrollUp = 0}) async {
  await t.pumpWidget(host(page));
  await t.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: waitMs)));
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
  if (scrollUp != 0) {
    final lv = find.byType(ListView);
    if (lv.evaluate().isNotEmpty) {
      await t.drag(lv.first, Offset(0, -scrollUp));
      await t.pump(const Duration(milliseconds: 400));
    }
  }
  t.takeException();
  await expectLater(find.byType(MaterialApp),
      matchesGoldenFile('../sweep/${_phase}_$name.png'));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home', (t) async {
    await boot(t);
    await snap(t, 'home', const V3HomePage());
  });

  testWidgets('agpeya', (t) async {
    await boot(t);
    await snap(t, 'agpeya', const V3AgpeyaPage());
  });

  testWidgets('reader', (t) async {
    await boot(t);
    await snap(t, 'reader', const V3ReaderPage(bookIndex: 40, chapter: 1));
  });

  testWidgets('cards', (t) async {
    await boot(t);
    const voices = <String>[
      kReaderBarsoumName,
      kReaderNosshyName,
      kReaderIbrahimMarkName,
      kReaderOnav,
    ];
    Widget bar({bool downloads = true, bool allStates = false}) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Material(
          color: const Color(0xFF0A1628),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Align(
              alignment: Alignment.center,
              child: V3PlayerBar(
                playing: true,
                onListen: () {},
                statusText: 'بيتقرأ: إنجيل مرقس — الأصحاح ١',
                progress: 0.34,
                nowPos: '01:12',
                totalPos: '05:40',
                voices: voices,
                voice: kReaderBarsoumName,
                onVoice: (_) {},
                onSeek: (_) {},
                onDownload: downloads ? () {} : null,
                speedLabel: '1.0x',
                onSpeed: () {},
                onSleep: () {},
                onOptions: () {},
                onCollapse: () {},
                showChapterVerse: true,
                prevLabel: 'إصحاح',
                nextLabel: 'إصحاح',
                onPrev: () {},
                onNext: () {},
                onPrevVerse: () {},
                onNextVerse: () {},
              ),
            ),
          ),
        ),
      );
    }

    await snap(t, 'cards', bar(allStates: true));
  });

  testWidgets('versebar', (t) async {
    await boot(t);
    final verses = Bible.books[40].chapters[0];
    await snap(
        t,
        'versebar',
        V3Reader(
          book: 'إنجيل مرقس',
          chapter: 1,
          chapters: 16,
          verses: verses,
          activeVerse: 19,
          playing: true,
          voices: const [kReaderBarsoumName],
          voice: kReaderBarsoumName,
          onSeek: (_) {},
          onVoice: (_) {},
          onChapter: (_) {},
          onBack: () {},
        ));
  });

  // مش رندر: بيتأكد إن دوسة رقم الآية في الشريط بتبعت الرقم الصح.
  testWidgets('versebar_tap', (t) async {
    await boot(t);
    int? picked;
    final verses = Bible.books[40].chapters[0];
    await t.pumpWidget(host(V3Reader(
      book: 'إنجيل مرقس',
      chapter: 1,
      chapters: 16,
      verses: verses,
      activeVerse: 19,
      playing: true,
      voices: const [kReaderBarsoumName],
      voice: kReaderBarsoumName,
      onSeek: (_) {},
      onVoice: (_) {},
      onChapter: (_) {},
      onBack: () {},
      onPickVerse: (v) => picked = v,
    )));
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1200)));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
    final hits = find.textContaining('22');
    var tapped = false;
    for (var i = 0; i < hits.evaluate().length; i++) {
      final c = t.getCenter(hits.at(i));
      if (c.dy < 120) {
        await t.tapAt(c);
        tapped = true;
        break;
      }
    }
    await t.pump(const Duration(milliseconds: 300));
    // ignore: avoid_print
    print('TAP-RESULT tapped=$tapped picked=$picked');
    expect(tapped, isTrue);
    expect(picked, 22);
  });

  Future<void> dragSnap(WidgetTester t, String name, double dy,
      {int chapter = 1}) async {
    await t.pumpWidget(host(V3ReaderPage(bookIndex: 40, chapter: chapter)));
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1600)));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
    final lv = find.byType(ListView);
    await t.drag(lv.evaluate().isNotEmpty ? lv.first : find.byType(V3ReaderPage),
        Offset(0, dy));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    t.takeException();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../sweep/${_phase}_$name.png'));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('clip2_before', (t) async {
    await boot(t);
    await dragSnap(t, 'clip2_before', -233);
  });

  testWidgets('clip2_after', (t) async {
    await boot(t);
    await dragSnap(t, 'clip2_after', -233);
  });

  testWidgets('mask_normal', (t) async {
    await boot(t);
    debugClipLog = true;
    await dragSnap(t, 'mask_normal', -233);
  });

  testWidgets('clean_scroll', (t) async {
    await boot(t);
    debugClipLog = true;
    await dragSnap(t, 'clean_scroll', -520, chapter: 5);
  });

  testWidgets('clean_end', (t) async {
    await boot(t);
    debugClipLog = true;
    await dragSnap(t, 'clean_end', -6000, chapter: 5);
  });

  testWidgets('clean_rest', (t) async {
    await boot(t);
    debugClipLog = true;
    await snap(t, 'clean_rest', const V3ReaderPage(bookIndex: 40, chapter: 1));
  });

  testWidgets('clip_mask', (t) async {
    await boot(t);
    debugClipLog = true;
    await dragSnap(t, 'clip_mask', -233);
    debugClipLog = false;
  });

  testWidgets('clip_nomask', (t) async {
    await boot(t);
    await dragSnap(t, 'clip_nomask', -233);
  });

  testWidgets('clip_before', (t) async {
    await boot(t);
    await snap(t, 'clip_before', const V3ReaderPage(bookIndex: 40, chapter: 1));
  });

  testWidgets('clip_after', (t) async {
    await boot(t);
    await snap(t, 'clip_after', const V3ReaderPage(bookIndex: 40, chapter: 1));
  });

  testWidgets('about', (t) async {
    await boot(t);
    debugUpdateCardFeed(null);
    await snap(t, 'about', const V3About(version: '0.1.91'));
  });

  testWidgets('about_update', (t) async {
    await boot(t);
    debugUpdateCardFeed(const UpdateInfo(
      version: '0.1.92',
      build: 109,
      url: 'https://example.com/u/9f3c1b7e2a/engilify-0.1.92.apk',
      notes: 'شريط أرقام الآيات في القارئ، وإصلاحات في المشغّل.',
    ));
    await snap(t, 'about_update', const V3About(version: '0.1.91'));
    debugUpdateCardFeed(null);
  });

  testWidgets('comm', (t) async {
    await boot(t);
    await snap(
        t,
        'comm',
        Directionality(
          textDirection: TextDirection.rtl,
          child: Material(
            color: const Color(0xFF0A1628),
            child: const Align(
              alignment: Alignment.center,
              child: V3CommentarySheet(bookIndex: 41, chapter: 1, verse: 1),
            ),
          ),
        ),
        scrollUp: -500);
  });

  testWidgets('library', (t) async {
    await boot(t);
    await snap(
        t,
        'library',
        V3Bookmarks(
          onBack: () {},
          onOpenBible: () {},
          items: const [],
          onNav: (_) {},
        ));
  });

  testWidgets('search', (t) async {
    await boot(t);
    await t.pumpWidget(host(const V3SearchPage()));
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1600)));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
    await t.enterText(find.byType(TextField).first, 'زززززز');
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 900)));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
    t.takeException();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../sweep/${_phase}_search.png'));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
