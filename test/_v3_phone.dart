import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/reader_v3.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
import 'final_test.dart' show host;

Future<void> loadFonts() async {
  for (final w in [400, 500, 600, 700, 800]) {
    final d = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    await (FontLoader('Cairo')..addFont(Future.value(d))).load();
  }
  final n = await rootBundle.load('assets/fonts/NotoNaskhArabic.ttf');
  await (FontLoader('Naskh')..addFont(Future.value(n))).load();
  const fams = <String, List<(int, String)>>{
    'Amiri': [(400, 'Amiri-Regular'), (700, 'Amiri-Bold')],
    'Almarai': [(400, 'Almarai-Regular'), (700, 'Almarai-Bold'), (800, 'Almarai-ExtraBold')],
    'Alexandria': [
      (300, 'Alexandria-300'),
      (400, 'Alexandria-400'),
      (500, 'Alexandria-500'),
      (800, 'Alexandria-800')
    ],
    'ReadexPro': [
      (200, 'ReadexPro-200'),
      (400, 'ReadexPro-400'),
      (500, 'ReadexPro-500'),
      (700, 'ReadexPro-700')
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
    final f = File(
        '/home/sandbox/tc/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    final b = f.readAsBytesSync();
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(b.buffer))))
        .load();
  } catch (_) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shoot(WidgetTester tester, Widget screen, String name,
      {int extraPumps = 0, int settleMs = 700, Key? tapKey, int waitMs = 800, double dragUp = 0}) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prevOnError);
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR: ${d.exception}');
    };
    await tester.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await tester.pumpWidget(host(screen));
      await Future<void>.delayed(Duration(milliseconds: settleMs));
    });
    await tester.pump(const Duration(milliseconds: 250));
    for (var i = 0; i < extraPumps; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    if (tapKey != null) {
      await tester.tap(find.byKey(tapKey), warnIfMissed: false);
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(Duration(milliseconds: waitMs)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    if (dragUp > 0) {
      await tester.drag(
          find.byType(SingleChildScrollView).last, Offset(0, -dragUp));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('v3/$name.png'));
  }

  Widget phoneReader(int mode, int active, Map<int, GlobalKey> keys,
      ScrollController ctl,
      {int? selected, bool collapsed = false, Widget? backdrop}) {
    final vs = Bible.books[39].chapters[0];
    return V3Reader(
      controller: ctl,
      backdrop: backdrop,
      transparentBg: backdrop != null,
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
      onPrevChapter: () {},
      onNextChapter: () {},
      onPrevVerse: () {},
      onNextVerse: () {},
      onOptions: () {},
      playerCollapsed: collapsed,
    );
  }

  testWidgets('phone_full', (t) async {
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      // ignore: avoid_print
      print('BOOK39=${Bible.books[39].name}');
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl1 = ScrollController();
    await shoot(t, phoneReader(0, 0, keys, ctl1, selected: 1), 'phone_calc');
    // ignore: avoid_print
    print('OFFSET_FULL=${ctl1.offset}');
    final keys2 = {for (final k in keys.keys) k: GlobalKey()};
    final ctl2 = ScrollController(initialScrollOffset: ctl1.offset);
    await shoot(t, phoneReader(0, 0, keys2, ctl2, selected: 1), 'phone_full');
    final r1 = keys2[1]!.currentContext!.findRenderObject() as RenderBox;
    // ignore: avoid_print
    print('FULL v1.top=${r1.localToGlobal(Offset.zero).dy.toStringAsFixed(1)}');
  });

  testWidgets('phone_focus', (t) async {
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl = ScrollController();
    await shoot(t, phoneReader(1, 0, keys, ctl, selected: 1), 'phone_focus',
        extraPumps: 10);
    final r1 = keys[1]!.currentContext!.findRenderObject() as RenderBox;
    // ignore: avoid_print
    print('FOCUS v1.top=${r1.localToGlobal(Offset.zero).dy.toStringAsFixed(1)}');
  });

  testWidgets('phone_para', (t) async {
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl = ScrollController();
    await shoot(t, phoneReader(2, 0, keys, ctl), 'phone_para', extraPumps: 10);
  });

  testWidgets('player_collapsed', (t) async {
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl = ScrollController();
    await shoot(t, phoneReader(0, 0, keys, ctl, selected: 1, collapsed: true),
        'player_collapsed');
  });

  testWidgets('nav_tabs', (t) async {
    await shoot(
        t,
        Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: V3.ground,
            body: Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < 5; i++) V3Nav(active: i, onPick: (_) {}),
              ]),
            ),
          ),
        ),
        'nav_tabs');
  });

  testWidgets('options_sheet', (t) async {
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl = ScrollController();
    final reader = phoneReader(0, 0, keys, ctl, selected: 1);
    await shoot(
        t,
        Stack(children: [
          Positioned.fill(child: reader),
          const Positioned.fill(
              child: ColoredBox(color: Color(0xAA000000))),
          Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: V3OptionsSheet(
                  bookIndex: 39,
                  chapter: 1,
                  verses: Bible.books[39].chapters[0])),
        ]),
        'options_sheet',
        extraPumps: 6);
  });

  testWidgets('options_sheet_bottom', (t) async {
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl = ScrollController();
    final reader = phoneReader(0, 0, keys, ctl, selected: 1);
    await shoot(
        t,
        Stack(children: [
          Positioned.fill(child: reader),
          const Positioned.fill(child: ColoredBox(color: Color(0xAA000000))),
          Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: V3OptionsSheet(
                  bookIndex: 39,
                  chapter: 1,
                  verses: Bible.books[39].chapters[0])),
        ]),
        'options_sheet_bottom',
        extraPumps: 6,
        dragUp: 700);
  });

  testWidgets('nav_home', (t) async {
    await shoot(
        t,
        Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: V3.ground,
            body: Center(child: V3Nav(active: 0, onPick: (_) {})),
          ),
        ),
        'nav_home');
  });

  testWidgets('phone_bar_hidden', (t) async {
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl = ScrollController();
    await shoot(t, phoneReader(0, 0, keys, ctl), 'phone_bar_hidden',
        extraPumps: 6);
  });

  testWidgets('verse_bar', (t) async {
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      await Bible.load();
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
    });
    final ctl = ScrollController();
    await shoot(t, phoneReader(0, 0, keys, ctl, selected: 1), 'verse_bar',
        extraPumps: 6);
  });

  testWidgets('bg_dim', (t) async {
    late Map<int, GlobalKey> keys;
    await t.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await AppState.init();
      await Bible.load();
      final vs = Bible.books[39].chapters[0];
      keys = {for (var i = 0; i < vs.length; i++) i: GlobalKey()};
      final photo = AppState.backgrounds
          .firstWhere((b) => b.asset != null && !b.light && b.video == null,
              orElse: () => AppState.backgrounds.first);
      AppState.setBg(photo.id);
      AppState.setBgDim(2);
      AppState.setBgTint(0);
    });
    final ctl = ScrollController();
    await shoot(
        t,
        phoneReader(0, 0, keys, ctl,
            backdrop: V3Backdrop(bg: AppState.bgById(AppState.bgId.value))),
        'bg_dim',
        extraPumps: 6);
  });

  testWidgets('button_press', (t) async {
    await shoot(
        t,
        Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: V3.ground,
            body: Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('في الراحة', style: V3.ui(12, FontWeight.w600, V3.ink3)),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  V3Claude(text: 'تفسير', icon: Icons.menu_book_rounded, height: 44, onTap: () {}),
                  const SizedBox(width: 18),
                  V3Claude(text: 'تفسير', icon: Icons.menu_book_rounded, height: 44, onTap: () {}),
                ]),
                const SizedBox(height: 30),
                Text('مضغوط (ميل ٢٥° + ظل داخلي)', style: V3.ui(12, FontWeight.w600, V3.ink3)),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  V3Claude(text: 'تفسير', icon: Icons.menu_book_rounded, height: 44, onTap: () {}, forcePressed: true),
                  const SizedBox(width: 18),
                  V3Claude(text: 'مشاركة', height: 44, onTap: () {}, forcePressed: true),
                ]),
              ]),
            ),
          ),
        ),
        'button_press');
  });
}
