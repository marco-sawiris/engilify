// رندر لكل شاشات التطبيق بالترتيب اللي المستخدم بيمشي فيه (طلب ماركو ٢٢/١٢).
// كل الصور من كود التطبيق نفسه (RepaintBoundary + toImage) — مفيش موك أب.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/agpeya_player.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/highlights.dart';
import 'package:engilify/hosted_audio.dart' show agpeyaUrlFor, kAgpeyaReaderSlug;
import 'package:engilify/reading_plan.dart';
import 'package:engilify/newui/v3/entries_v3.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/newui/v3/reader_v3.dart';
import 'package:engilify/newui/v3/liturgy_read_v3.dart';
import 'package:engilify/content/local_content.dart';
import 'package:engilify/content/liturgy_content.dart';
import 'package:engilify/newui/v3/search_page_v3.dart';
import 'package:engilify/newui/v3/home_glass.dart' show HomeTokens;
import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/glass_image_button.dart';
import 'package:engilify/newui/v3/agpeya_read_v3.dart';
import 'package:engilify/newui/v3/options_sheet_v3.dart';
import 'package:engilify/newui/v3/font_sheet_v3.dart' show showV3FontSheet;
import 'package:engilify/newui/v3/reader_tools_v3.dart'
    show showV3AmbientSheet, showV3BackgroundSheet, showV3SizeSheet;
import 'package:engilify/screens/module_screen.dart' show showAgpeyaReaderSheet;
import 'package:engilify/screens/splash_screen.dart';
import '_shots.dart' show loadFonts;
import 'final_test.dart' show host;

/// شاشة بتفتح شيت فوق الشاشة اللي الشيت بيتفتح منها فعلاً في التطبيق.
class _SheetHost extends StatefulWidget {
  final void Function(BuildContext) open;
  final Widget behind;
  const _SheetHost(this.open, {required this.behind});
  @override
  State<_SheetHost> createState() => _SheetHostState();
}

class _SheetHostState extends State<_SheetHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 600))
          .then((_) => widget.open(context));
    });
  }

  @override
  Widget build(BuildContext context) => widget.behind;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> seedUser() async {
    for (final c in [1, 2, 3, 4, 5]) {
      AppState.markRead(42, c);
    }
    for (final c in [1, 2, 3]) {
      AppState.markRead(43, c);
    }
    AppState.saveReading('يوحنا', 8, 12);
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

  Future<void> snap(
    WidgetTester t,
    String name,
    Widget screen, {
    Future<void> Function()? seed,
    double preScroll = 0,
    int settleMs = 1100,
    String? tapText,
    int afterTapMs = 1200,
    bool scrollLast = false,
    bool swipePlayerDown = false,
    List<String> precache = const [],
  }) async {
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
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR $name: ${d.exception}');
    };
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      if (seed != null) await seed();
    });
    await t.pumpWidget(RepaintBoundary(key: key, child: host(screen)));
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    if (precache.isNotEmpty) {
      // صور الخلفية محتاجة تتحمّل جوه runAsync وإلا بتطلع فاضية في الرندر.
      await t.runAsync(() async {
        for (final a in precache) {
          final stream = AssetImage(a).resolve(ImageConfiguration.empty);
          final done = Completer<void>();
          late ImageStreamListener l;
          l = ImageStreamListener((_, __) {
            if (!done.isCompleted) done.complete();
          }, onError: (e, s) {
            if (!done.isCompleted) done.complete();
          });
          stream.addListener(l);
          await done.future.timeout(const Duration(seconds: 6),
              onTimeout: () {});
          stream.removeListener(l);
        }
      });
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
    }
    await t.runAsync(() async {
      await Future<void>.delayed(Duration(milliseconds: settleMs));
    });
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    if (tapText != null && find.text(tapText).evaluate().isNotEmpty) {
      await t.tap(find.text(tapText).first, warnIfMissed: false);
      await t.pump();
      await t.runAsync(() async {
        await Future<void>.delayed(Duration(milliseconds: afterTapMs));
      });
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
    }
    if (preScroll > 0) {
      final sc = find.byType(Scrollable);
      await t.drag(scrollLast ? sc.last : sc.first, Offset(0, -preScroll));
      await t.pump();
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
    }
    if (swipePlayerDown) {
      // سحب لتحت على المشغل عشان يطوى (ماركو ٢٣/١٢).
      await t.flingFrom(const Offset(180, 640), const Offset(0, 220), 1200);
      await t.pump();
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 700));
      });
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 90));
      }
    }
    t.takeException();
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 2.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    // ignore: avoid_print
    print('SHOT $name.png');
  }

  const sample = [
    'طُوبَى لِلْمَسَاكِينِ بِالرُّوحِ، لِأَنَّ لَهُمْ مَلَكُوتَ السَّمَاوَاتِ.',
    'طُوبَى لِلْجِيَاعِ إِلَى الْبِرِّ، لِأَنَّهُمْ يُشْبَعُونَ.',
    'طُوبَى لِلرُّحَمَاءِ، لِأَنَّهُمْ يَرْحَمُونَ. طُوبَى لِلْأَنْقِيَاءِ الْقَلْبِ، لِأَنَّهُمْ يُعَايِنُونَ اللهَ.',
    'طُوبَى لِصَانِعِي السَّلَامِ، لِأَنَّهُمْ أَبْنَاءَ اللهِ يُدْعَوْنَ.',
  ];

  /// قارئ بصورة خلفية حقيقية — الشيت بيتفتح فوقه زي التطبيق بالظبط.
  Widget photoReader() => V3Reader(
        book: 'يوحنا',
        chapter: 8,
        verses: sample,
        playing: false,
        transparentBg: true,
        backdrop: V3Backdrop(bg: AppState.bgById('ph-sea')),
      );

  /// قارئ بيشغّل: الآية اللي بتتقرأ كلها متلوّنة (لون التظليل).
  Widget playingReader() => V3Reader(
        book: 'يوحنا',
        chapter: 8,
        verses: sample,
        playing: true,
        activeVerse: 0,
        transparentBg: true,
        backdrop: V3Backdrop(bg: AppState.bgById('ph-sea')),
      );

  // 01 السبلاش
  testWidgets('01', (t) async => snap(t, '01-splash',
      const SplashScreen(progress: 0.65), seed: seedUser));

  // 02 الرئيسية
  testWidgets('02', (t) async =>
      snap(t, '02-home', const V3HomePage(), seed: seedUser));

  // 02p أنيميشن ضغط زرار الآية — إطار بإطار (ماركو ٢٣/١٢)
  testWidgets('02p', (t) async {
    const frames = 26;
    final dir = Directory('test/shots/press');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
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
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR press: ${d.exception}');
    };
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await seedUser();
    });
    await t.pumpWidget(RepaintBoundary(key: key, child: host(const V3HomePage())));
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1800));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    for (var i = 0; i < frames; i++) {
      final half = (frames - 1) / 2;
      final v = i <= half ? i / half : (frames - 1 - i) / half;
      HomeGlass.debugPress.value = v;
      await t.pump(const Duration(milliseconds: 16));
      await t.runAsync(() async {
        final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 2.0);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        File('test/shots/press/f${i.toString().padLeft(2, '0')}.png')
            .writeAsBytesSync(bd!.buffer.asUint8List());
      });
    }
    HomeGlass.debugPress.value = null;
    // ignore: avoid_print
    print('SHOT press frames');
  });

  // 02q ضغط حقيقي (مش debugPress) على زر آية وكارت «تابع» — صور ثابتة
  // عشان نتأكد إن الكارت والزر اللي جواه بيميلوا مع بعض (ماركو ٢٣/١٢).
  testWidgets('02q', (t) async {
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
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR 02q: ${d.exception}');
    };
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await seedUser();
    });
    await t.pumpWidget(
        RepaintBoundary(key: key, child: host(const V3HomePage())));
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1800));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }

    Future<void> shoot(String name) async {
      await t.runAsync(() async {
        final ro =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 2.0);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
      });
    }

    // زر «استمع» مضغوط
    var g = await t.startGesture(t.getCenter(find.text('استمع')));
    await t.pump(const Duration(milliseconds: 300));
    await shoot('02q-press-verse');
    // إلغاء بدل الرفع: الرفع بيعمل tap ويفتح المشغّل، وإحنا عايزين
    // الرئيسية زي ما هي للصورة اللي بعدها.
    await g.cancel();
    await t.pump(const Duration(milliseconds: 400));

    // كارت «تابع» مضغوط مطوّل — الضغط بعيد عن الزر اللي جواه
    final cont = find
        .ancestor(
            of: find.textContaining('من 21'), matching: find.byType(HomeGlass))
        .first;
    final r = t.getRect(cont);
    g = await t.startGesture(Offset(r.center.dx + r.width * 0.2, r.center.dy));
    await t.pump(const Duration(milliseconds: 400));
    await shoot('02q-press-continue');
    await g.cancel();
    await t.pump(const Duration(milliseconds: 400));
    // ignore: avoid_print
    print('SHOT press stills');
  });

  // 02r فيديو الضغط الحقيقي: زر «استمع» وكارت «تابع» — إطار بإطار من
  // إيماءة حقيقية (ماركو ٢٣/١٢).
  testWidgets('02r', (t) async {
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
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR 02r: ${d.exception}');
    };
    final dir = Directory('test/shots/press2');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await seedUser();
    });
    await t.pumpWidget(
        RepaintBoundary(key: key, child: host(const V3HomePage())));
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1800));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }

    Future<void> shot(String prefix, int i) async {
      await t.runAsync(() async {
        final ro =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 2.0);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        File('test/shots/press2/$prefix${i.toString().padLeft(2, '0')}.png')
            .writeAsBytesSync(bd!.buffer.asUint8List());
      });
    }

    Future<void> cycle(String prefix, Offset at, double holdMs) async {
      var i = 0;
      await shot(prefix, i++);
      await shot(prefix, i++);
      final g = await t.startGesture(at);
      for (var k = 0; k < 14; k++) {
        await t.pump(const Duration(milliseconds: 16));
        await shot(prefix, i++);
      }
      for (var k = 0; k < holdMs ~/ 33; k++) {
        await t.pump(const Duration(milliseconds: 33));
        await shot(prefix, i++);
      }
      await g.cancel();
      for (var k = 0; k < 14; k++) {
        await t.pump(const Duration(milliseconds: 16));
        await shot(prefix, i++);
      }
      await t.pump(const Duration(milliseconds: 200));
      await shot(prefix, i++);
      await shot(prefix, i++);
      // ignore: avoid_print
      print('SHOT $prefix frames=$i');
    }

    // ١) زر «استمع»
    await cycle('a', t.getCenter(find.text('استمع')), 500);
    // ٢) كارت «تابع» — الضغط بعيد عن الزر اللي جواه
    final cont = find
        .ancestor(
            of: find.textContaining('من 21'), matching: find.byType(HomeGlass))
        .first;
    final r = t.getRect(cont);
    await cycle('b', Offset(r.center.dx + r.width * 0.2, r.center.dy), 500);
  });

  // 07f القارئ أثناء التشغيل — الآية كلها متلوّنة
  testWidgets('07f', (t) async =>
      snap(t, '07f-reader-sync', playingReader(), seed: seedUser));

  // 03 الكتاب المقدس — بطاقات العهدين
  testWidgets('03', (t) async =>
      snap(t, '03-bible', const V3BooksPage(tab: 0), seed: seedUser));

  // 03p كارت السفر مضغوط — إيماءة حقيقية مش حالة مزيفة (ماركو ٢٣/١٢).
  testWidgets('03p', (t) async {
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
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR 03p: ${d.exception}');
    };
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await seedUser();
    });
    await t.pumpWidget(
        RepaintBoundary(key: key, child: host(const V3BooksPage(tab: 0))));
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1800));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }

    Future<void> shoot(String name) async {
      await t.runAsync(() async {
        final ro =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 2.0);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
      });
    }

    // أول كارت سفر مضغوط ومتساب (إلغاء بدل الرفع عشان مايفتحش السفر).
    final card = find.byType(GlassImageButton).first;
    final g = await t.startGesture(t.getCenter(card));
    await t.pump(const Duration(milliseconds: 150));
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 120));
    await shoot('03p-book-press');
    await g.cancel();
    await t.pump(const Duration(milliseconds: 400));
    // ignore: avoid_print
    print('SHOT press 03p');
  });

  // 03v فيديو ضغط كارت السفر — إطارات من إيماءة حقيقية (ماركو ٢٣/١٢).
  testWidgets('03v', (t) async {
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
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR 03v: ${d.exception}');
    };
    final dir = Directory('test/shots/press3');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await seedUser();
    });
    await t.pumpWidget(
        RepaintBoundary(key: key, child: host(const V3BooksPage(tab: 0))));
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1800));
    });
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }

    var fi = 0;
    Future<void> frame() async {
      final name = 'press3/f${fi.toString().padLeft(2, '0')}';
      fi++;
      await t.runAsync(() async {
        final ro =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 2.0);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        File('test/shots/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
      });
    }

    final card = find.byType(GlassImageButton).first;
    // راحة قبل الضغط
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 40));
      await frame();
    }
    final g = await t.startGesture(t.getCenter(card));
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 40));
      await frame();
    }
    await g.cancel();
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 40));
      await frame();
    }
    // ignore: avoid_print
    print('SHOT press frames 03v = $fi');
  });

  // 03c مقارنة حافة ٤٫٥ مع ١٫٥ على نفس كارت السفر (ماركو ٢٣/١٢).
  testWidgets('03c', (t) async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
    m.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(1080, 1000);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    final prev = FlutterError.onError;
    addTearDown(() => FlutterError.onError = prev);
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR 03c: ${d.exception}');
    };
    final key = GlobalKey();
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
    });
    Widget card(double radius, String tag) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassImageButton(
              image: const AssetImage('assets/headers/hdr_moses.webp'),
              size: 150,
              borderRadius: radius,
              borderWidth: 1.5,
              imageAlignment: Alignment.centerLeft,
            ),
            const SizedBox(height: 10),
            Text(tag,
                style: const TextStyle(
                    fontFamily: 'Cairo', fontSize: 15, color: Colors.white)),
          ],
        );
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: ColoredBox(
            color: const Color(0xFF071B3B),
            child: Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                card(20, '20'),
                const SizedBox(width: 22),
                card(14, '14'),
              ]),
            ),
          ),
        ),
      ),
    ));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 90));
    }
    await t.runAsync(() async {
      final ro = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      File('test/shots/03c-border.png').writeAsBytesSync(bd!.buffer.asUint8List());
    });
    // ignore: avoid_print
    print('SHOT 03c-border.png');
  });

  // 04 قايمة القرّاء
  testWidgets('04', (t) async => snap(
      t,
      '04-readers',
      _SheetHost((c) => showAgpeyaReaderSheet(c),
          behind: const V3AgpeyaReadPage(
              entryId: 'agpeya-terce', title: 'الساعة الثالثة')),
      seed: seedUser,
      settleMs: 1500));

  // 05 قايمة الأسفار (العهد الجديد)
  testWidgets('05', (t) async =>
      snap(t, '05-books', const V3BooksPage(tab: 1), seed: seedUser));

  // 05c قايمة الأسفار بعرض «قائمة» — فاصل العهد والأقسام
  testWidgets('05c', (t) async => snap(t, '05c-books-list',
      const V3BooksPage(tab: 1), seed: () async {
    await seedUser();
    AppState.setBooksLayout('list');
  }));

  // 05b شيت خط النص — كل نمط زرار لوحده
  testWidgets('05b', (t) async => snap(
      t, '05b-font-sheet', _SheetHost((c) => showV3FontSheet(c),
          behind: const V3ReaderPage(bookIndex: 42, chapter: 8)),
      seed: seedUser, settleMs: 1600));

  // 06 اختيار الإصحاح
  testWidgets('06', (t) async => snap(
      t,
      '06-chapters',
      const V3Chapters(
        bookName: 'يوحنا',
        chapterCount: 21,
        read: {1, 2, 3, 4, 5},
        resumeAt: 8,
      ),
      seed: seedUser));

  // 07 شاشة القراءة والتظليل شغال كلمة-كلمة
  testWidgets('07', (t) async => snap(
      t,
      '07-reader-highlight',
      const V3Reader(
        book: 'متى',
        chapter: 5,
        verses: sample,
        activeVerse: 2,
        verseProgress: 0.55,
      ),
      seed: seedUser,
      settleMs: 1400));

  // 07b شاشة القراءة كاملة
  testWidgets('07b', (t) async => snap(
      t, '07b-reader', const V3ReaderPage(bookIndex: 42, chapter: 8),
      seed: seedUser, settleMs: 1500));

  // 07e القارئ بعد التمرير: البار الثابت فوق والنص بيتحرك تحته (ماركو ٢٢/١٢)
  testWidgets('07e', (t) async => snap(
      t, '07e-reader-scrolled', const V3ReaderPage(bookIndex: 42, chapter: 8),
      seed: seedUser, settleMs: 1500, preScroll: 560));

  // 07c المشغل مفتوح جوه شاشة القراءة
  testWidgets('07c', (t) async => snap(
      t, '07c-reader-player', const V3ReaderPage(bookIndex: 42, chapter: 8),
      seed: seedUser, settleMs: 1500, preScroll: 620));

  // 07d شيت «حجم الخط» فوق القارئ — زجاج شفاف
  testWidgets('07d', (t) async => snap(
      t, '07d-size-sheet', _SheetHost((c) => showV3SizeSheet(c),
          behind: const V3ReaderPage(bookIndex: 42, chapter: 8)),
      seed: seedUser, settleMs: 1600));

  // 08 شيت الخيارات
  testWidgets('08', (t) async => snap(
      t,
      '08-options',
      const _SheetHost(_openOptions,
          behind: V3ReaderPage(bookIndex: 42, chapter: 8)),
      seed: seedUser,
      settleMs: 1500));

  // 09 شيت الخلفيات — صور
  testWidgets('09', (t) async => snap(
      t, '09-background-pics', _SheetHost((c) => showV3BackgroundSheet(c),
          behind: const V3ReaderPage(bookIndex: 42, chapter: 8)),
      seed: seedUser, settleMs: 1600, tapText: 'صور'));

  // 10 تاب الفيديوهات
  testWidgets('10', (t) async => snap(
      t, '10-videos', _SheetHost((c) => showV3BackgroundSheet(c),
          behind: const V3ReaderPage(bookIndex: 42, chapter: 8)),
      seed: seedUser, settleMs: 1600, tapText: 'فيديو'));

  // 11 شيت الأصوات المحيطة — صوتين مختارين، والشيت فوق صورة خلفية حقيقية
  // (عشان الشفافية تبان زي ما هي في التطبيق).
  testWidgets('11', (t) async => snap(
      t, '11-ambient', _SheetHost((c) => showV3AmbientSheet(c),
          behind: photoReader()), seed: () async {
        await seedUser();
        AppState.setBg('ph-sea');
        AppState.setAmbient('rain');
        AppState.setAmbientSecond('storm2');
        AppState.setVolume(0.6);
        AppState.setVolume2(0.35);
      }, settleMs: 1600, precache: const ['assets/bg/ph-sea.jpg']));

  // 11b نفس الشيت بعد التمرير — مستويين الصوتين مع بعض
  testWidgets('11b', (t) async => snap(
      t, '11b-ambient-levels', _SheetHost((c) => showV3AmbientSheet(c),
          behind: photoReader()), seed: () async {
        await seedUser();
        AppState.setBg('ph-sea');
        AppState.setAmbient('rain');
        AppState.setAmbientSecond('storm2');
        AppState.setVolume(0.6);
        AppState.setVolume2(0.35);
      }, settleMs: 1600, preScroll: 320, scrollLast: true,
          precache: const ['assets/bg/ph-sea.jpg']));

  // 12 الأجبية — القايمة
  testWidgets('12', (t) async =>
      snap(t, '12-agpeya', const V3AgpeyaPage(), seed: seedUser));

  // 12r8 نفس شاشة الأجبية بكرف ٨ بدل ١٤ (مقارنة ماركو ٢٣/١٢).
  testWidgets('12r8', (t) async {
    V3.debugPillRadius = 8;
    try {
      await snap(t, '12-agpeya-r8', const V3AgpeyaPage(), seed: seedUser);
    } finally {
      V3.debugPillRadius = null;
    }
  });

  // 13 الأجبية — شاشة الصلاة والتظليل شغال
  testWidgets('13', (t) async {
    await snap(t, '13-agpeya-read',
        const _AgpeyaReadHost(), seed: seedUser, settleMs: 2000);
  });

  // 13c الأجبية والمشغل مطوي — الشاشة بترجع مساحة القراءة
  testWidgets('13c', (t) async => snap(
      t, '13c-agpeya-collapsed', const _AgpeyaReadHost(),
      seed: seedUser, settleMs: 2000, swipePlayerDown: true));

  // 13d الأجبية وفهرس الساعة مفتوح — زي ما هو في الكود دلوقتي (ماركو ٢٣/١٢)
  testWidgets('13d', (t) async => snap(
      t, '13d-agpeya-index', const _AgpeyaReadHost(),
      seed: seedUser,
      settleMs: 2000,
      tapText: 'المحتويات',
      afterTapMs: 1600));

  // 13b الأجبية بخلفية مختارة — الخلفية تبان ورا النص والمشغل
  testWidgets('13b', (t) async => snap(
      t, '13b-agpeya-bg', const _AgpeyaReadHost(), seed: () async {
        await seedUser();
        AppState.setBg('ph-sea');
      }, settleMs: 2000, precache: const ['assets/bg/ph-sea.jpg']));

  // 14 المنجلية
  testWidgets('14', (t) async =>
      snap(t, '14-mangalia', const V3MangaliaPage(), seed: seedUser));

  // 15 الإحصائيات
  // 15 الإحصائيات الروحية — بيانات حقيقية بصيغة التطبيق (دقايق سمع لكل يوم)
  testWidgets('15', (t) async => snap(
      t, '15-stats', const V3StatsPage(), seed: () async {
        await seedUser();
        final now = DateTime.now();
        const mins = [12, 0, 25, 18, 30, 22, 18];
        var total = 0.0;
        for (var i = 0; i < 7; i++) {
          final d = now.subtract(Duration(days: 6 - i));
          final k = 'listen_${d.year.toString().padLeft(4, '0')}-'
              '${d.month.toString().padLeft(2, '0')}-'
              '${d.day.toString().padLeft(2, '0')}';
          final secs = mins[i] * 60.0;
          await AppState.prefs.setDouble(k, secs);
          total += secs;
        }
        await AppState.prefs.setDouble('listen_total', total + 4 * 3600);
      }, settleMs: 1400));

  // 16 العلامات/مكتبتي
  testWidgets('16', (t) async =>
      snap(t, '16-bookmarks', const V3BookmarksPage(), seed: seedUser));

  // 17 الإعدادات
  testWidgets('17', (t) async =>
      snap(t, '17-settings', const V3SettingsPage(), seed: seedUser));

  // 18 عن التطبيق
  testWidgets('18', (t) async =>
      snap(t, '18-about', const V3AboutPage(), seed: seedUser));
  // ==== تدقيق ٢٢/١٢: باقي الشاشات ====
  testWidgets('19', (t) async =>
      snap(t, '19-search-empty', const V3SearchPage(), seed: seedUser));

  testWidgets('19b', (t) async => snap(
      t, '19b-search-results', const V3SearchPage(initialQuery: 'محبة'),
      seed: seedUser, settleMs: 2000));

  testWidgets('20', (t) async =>
      snap(t, '20-more', const V3MorePage(), seed: seedUser));

  testWidgets('21', (t) async =>
      snap(t, '21-progress', const V3ProgressPage(), seed: seedUser));

  testWidgets('22', (t) async =>
      snap(t, '22-plan', const V3PlanPage(), seed: seedUser));

  testWidgets('23', (t) async =>
      snap(t, '23-katameros', const V3ReadingsPage(tab: 0), seed: seedUser));

  testWidgets('23b', (t) async =>
      snap(t, '23b-synaxarium', const V3ReadingsPage(tab: 1), seed: seedUser));

  testWidgets('23c', (t) async =>
      snap(t, '23c-dallal', const V3ReadingsPage(tab: 4), seed: seedUser));

  testWidgets('23d', (t) async => snap(
      t, '23d-qandil', const V3ReadingsPage(tab: 5),
      seed: seedUser, settleMs: 1600));

  testWidgets('24', (t) async =>
      snap(t, '24-calendar', const V3CalendarPage(), seed: seedUser));

  testWidgets('25', (t) async =>
      snap(t, '25-katameros-page', const V3KatamerosPage(), seed: seedUser));

  testWidgets('26', (t) async =>
      snap(t, '26-synaxarium-page', const V3SynaxariumPage(), seed: seedUser,
          settleMs: 1800));

  testWidgets('27', (t) async => snap(
      t, '27-qandil-list', V3DocListPage(
        title: 'صلاة القنديل',
        sub: 'سر مسحة المرضى',
        posKey: 'kh-qandil',
        load: () async => docFromContent(
            await LocalContent.sections('khulagy', 'kh-qandil') ?? const []),
      ), seed: seedUser, settleMs: 2000));

  testWidgets('28', (t) async =>
      snap(t, '28-dallal', const V3DallalPage(), seed: seedUser, settleMs: 1800));

  testWidgets('29', (t) async =>
      snap(t, '29-mangalia-tabs', const V3MangaliaPage(), seed: seedUser));

  testWidgets('30', (t) async => snap(
      t, '30-sagda-list', V3DocListPage(
        title: 'صلاة السجدة',
        sub: 'صلاة السجدة',
        posKey: 'sagda',
        load: () async =>
            docFromLiturgy(await LiturgyContent.sections(LiturgyContent.sagda)),
      ), seed: seedUser, settleMs: 2000));

  testWidgets('31', (t) async => snap(t, '31-psalmody-kiahk',
      const V3MangaliaPage(), seed: seedUser, settleMs: 1500,
      tapText: 'الإبصلمودية الكيهكية', afterTapMs: 2200));

  testWidgets('32', (t) async => snap(t, '32-psalmody-annual',
      const V3MangaliaPage(), seed: seedUser, settleMs: 1500,
      tapText: 'الإبصلمودية السنوية', afterTapMs: 2200));

  testWidgets('33', (t) async => snap(t, '33-laqan-group',
      const V3MangaliaPage(), seed: seedUser, settleMs: 1500,
      tapText: 'صلوات اللقان', afterTapMs: 2200));
}





void _openOptions(BuildContext c) => showModalBottomSheet<void>(
      context: c,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const V3OptionsSheet(
          bookIndex: 42, chapter: 8, verses: ['طُوبَى لِلرُّحَمَاءِ.']),
    );

/// شاشة صلاة الأجبية بحالة مشغّل حقيقية (عشان التظليل يبان).
class _AgpeyaReadHost extends StatefulWidget {
  const _AgpeyaReadHost();
  @override
  State<_AgpeyaReadHost> createState() => _AgpeyaReadHostState();
}

class _AgpeyaReadHostState extends State<_AgpeyaReadHost> {
  @override
  void initState() {
    super.initState();
    final hour = ContentRegistry.byId('agpeya').entries.first;
    final reader = kAgpeyaReaderSlug.keys.first;
    AgpeyaPlayer.instance.readerName = reader;
    AgpeyaPlayer.instance.url.value = agpeyaUrlFor(reader, hour.id);
    AgpeyaPlayer.instance.entryId.value = hour.id;
    AgpeyaPlayer.instance.duration.value = const Duration(minutes: 40);
    AgpeyaPlayer.instance.position.value = const Duration(seconds: 8);
    _id = hour.id;
    _title = hour.title;
  }

  late final String _id;
  late final String _title;

  @override
  Widget build(BuildContext context) =>
      V3AgpeyaReadPage(entryId: _id, title: _title);
}
