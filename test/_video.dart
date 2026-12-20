// تسجيل فيديو من التطبيق الحقيقي: بنصوّر فريم كل 33ms (30fps) من نفس الويدجت
// اللي بيشتغل على الموبايل، وبعدين ffmpeg بيجمّعهم mp4.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/highlights.dart';
import 'package:engilify/newui/v3/live_pages.dart';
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

Future<void> seedUser() async {
  for (final c in [1, 2, 3, 4, 5]) {
    AppState.markRead(42, c);
  }
  for (final c in [1, 2, 3]) {
    AppState.markRead(43, c);
  }
  AppState.saveReading('يوحنا', 8, 12);
  for (final ref in ['يوحنا 3:16', 'مزمور 23:1', 'رومية 8:28']) {
    if (!AppState.isBookmarked(ref)) AppState.toggleBookmark(ref);
  }
  Highlights.map.value = {'42:8:12': 'cyan'};
}

void main() {
  final shotKey = GlobalKey();
  var n = 0;

  Future<void> boot(WidgetTester t, Widget screen) async {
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
    FlutterError.onError = (d) {
      // ignore: avoid_print
      print('WIDGET-ERROR: ${d.exception}');
    };
    await t.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await seedUser();
      await t.pumpWidget(RepaintBoundary(key: shotKey, child: host(screen)));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    for (var i = 0; i < 14; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> frames(WidgetTester t, String dir, int count) async {
    for (var i = 0; i < count; i++) {
      await t.pump(const Duration(milliseconds: 33));
      final boundary =
          shotKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final bytes = await t.runAsync(() async {
        final img = await boundary.toImage(pixelRatio: 1.5);
        final bd = await img.toByteData(format: ui.ImageByteFormat.png);
        img.dispose();
        return bd!.buffer.asUint8List();
      });
      Directory('/tmp/vid/$dir').createSync(recursive: true);
      File('/tmp/vid/$dir/f${n.toString().padLeft(4, '0')}.png')
          .writeAsBytesSync(bytes!);
      n++;
    }
  }

  testWidgets('vid main', (t) async {
    n = 0;
    await boot(t, const V3HomePage());
    await frames(t, 'vid1', 45);
    await frames(t, 'vid1', 35);
    await t.tap(find.text('العهدين · بالصوت').first, warnIfMissed: false);
    await frames(t, 'vid1', 55);
    await frames(t, 'vid1', 20);
    await t.tap(find.text('يو').first, warnIfMissed: false);
    await frames(t, 'vid1', 40);
    await t.tap(find.text('برسوم القمص إسحق').first, warnIfMissed: false);
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 900)));
    await frames(t, 'vid1', 70);
    await frames(t, 'vid1', 50);
  });

  testWidgets('vid button', (t) async {
    n = 0;
    await boot(t, const V3SettingsPage());
    await frames(t, 'vid2', 30);
    final g = await t.startGesture(t.getCenter(find.text('سميك').first));
    await frames(t, 'vid2', 45);
    await g.up();
    await frames(t, 'vid2', 25);
    final g2 = await t.startGesture(t.getCenter(find.text('رفيع').first));
    await frames(t, 'vid2', 45);
    await g2.up();
    await frames(t, 'vid2', 25);
    final g3 = await t.startGesture(t.getCenter(find.text('نمط 3').first));
    await frames(t, 'vid2', 45);
    await g3.up();
    await frames(t, 'vid2', 30);
  });
}
