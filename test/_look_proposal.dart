import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/agpeya_content.dart';
import 'package:engilify/content/agpeya_sentences.dart';
import 'package:engilify/newui/agpeya.dart';
import 'package:engilify/newui/look_proposal.dart';
import 'final_test.dart' show host;

Future<void> loadFonts() async {
  for (final w in [400, 500, 600, 700, 800]) {
    final d = await rootBundle.load('assets/fonts/Cairo-$w.ttf');
    await (FontLoader('Cairo')..addFont(Future.value(d))).load();
  }
  for (final f in ['Amiri-Regular', 'Amiri-Bold']) {
    final d = await rootBundle.load('assets/fonts/$f.ttf');
    await (FontLoader('Amiri')..addFont(Future.value(d))).load();
  }
  // الأيقونات من كاش الـflutter (مش أصل في التطبيق)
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
    tester.view.devicePixelRatio = 3.0; // 360×780 dp زي موبايل ماركو
    addTearDown(tester.view.reset);
    FlutterError.onError = (d) {};
    await tester.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await Bible.load();
      await tester.pumpWidget(host(screen));
      // الصور بتتحمّل في runAsync قبل الرسم
      for (final r in nxAgpeyaReaders) {
        final p = r.photo;
        if (p != null) await precacheImage(AssetImage(p), tester.element(find.byType(LookHome).first));
      }
      for (final a in [
        'assets/headers/hdr_john.webp',
        'assets/headers/hdr_mark.webp',
        'assets/headers/hdr_psalms.webp',
        'assets/img/ap_sext.jpg',
      ]) {
        await precacheImage(AssetImage(a), tester.element(find.byType(LookHome).first));
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('look/prop-$name.png'));
  }

  testWidgets('home', (t) => shoot(t, const LookHome(), 'home'));

  testWidgets('reader', (t) {
    final ch = Bible.books[42].chapters[3];
    return shoot(
      t,
      LookReader(
        title: 'يوحنا ٤',
        verses: [for (var i = 0; i < ch.length; i++) (ch[i], i == 3)],
      ),
      'reader',
    );
  });

  testWidgets('agpeya', (t) async {
    late Widget screen;
    await t.runAsync(() async {
      await AppState.init();
      final secs = (await AgpeyaContent.sections('agpeya-sext'))!;
      final per = AgpeyaSentenceBlocks.perSection(secs);
      const open = 7;
      screen = LookAgpeya(
        title: 'صلاة الساعة السادسة',
        sections: [for (final s in secs) s.title],
        open: open,
        body: per[open].take(5).toList(),
        active: 1,
      );
    });
    await shoot(t, screen, 'agpeya');
  });
}
