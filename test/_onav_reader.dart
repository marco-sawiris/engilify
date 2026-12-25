// كتاب الحياة: نص القارئ + تبديل الترجمة + التلوين (٢٥/١٢).
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/live_pages.dart';
import 'package:engilify/word_timings.dart';
import '_sweep.dart' show loadFonts, tester_view;
import 'final_test.dart' show host;

Future<void> shoot(WidgetTester t, String name, Widget page,
    Map<String, Object> prefs, {String? tap}) async {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async => null);
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (c) async => null);
  tester_view(t);
  final prev = FlutterError.onError;
  FlutterError.onError = (d) {
    final s = d.exceptionAsString().split('\n').first;
    if (s.contains('MissingPluginException') || s.contains('Timer is still pending')) return;
    print('WIDGET-ERROR[$name]: $s');
  };
  await t.runAsync(() async {
    await loadFonts();
    SharedPreferences.setMockInitialValues(prefs);
    await AppState.init();
    AppState.setDisplayMode(0);
    await Bible.load();
  });
  await t.pumpWidget(host(page));
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2600)));
  await t.pump(const Duration(milliseconds: 300));
  if (tap != null) {
    print('TAP matches=${find.text(tap).evaluate().length} translation_before=${Bible.translation}');
    await t.tap(find.text(tap).first);
    print('translation_after_tap=${Bible.translation}');
    print('DIALOGS after tap: ${find.byType(AlertDialog).evaluate().length}');
    await t.pump(const Duration(milliseconds: 400));
    print('DIALOGS after pump: ${find.byType(AlertDialog).evaluate().length}');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 900)));
    await t.pump(const Duration(milliseconds: 300));
  }
  t.takeException();
  FlutterError.onError = prev;
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('../sweep/$name.png'));
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 2));
}

void main() {
  final raw = jsonDecode(
      File('/home/sandbox/onav_align/out/drama-onav/MRK1.json').readAsStringSync());

  testWidgets('النص بيتبع القارئ', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() async {
      await AppState.init();
      await Bible.load();
    });
    // فان دايك افتراضيًا
    expect(Bible.translation, kTransVd);
    Bible.setTranslation(kTransOnav);
    final onav5 = Bible.books[40].chapters[0][4];
    Bible.setTranslation(kTransVd);
    final vd5 = Bible.books[40].chapters[0][4];
    print('ONAV 1:5 → $onav5');
    print('VD   1:5 → $vd5');
    expect(onav5.contains('مِنْطَقَةِ') || onav5.contains('منطقة'), isTrue);
    expect(vd5.contains('كُورَةِ') || vd5.contains('كورة'), isTrue);
    expect(Bible.hasOnav, isTrue);
    expect(Bible.books.length, 73);
  });

  for (final theme in ['light', 'dark']) {
    testWidgets('onav-drama-$theme', (t) async {
      V3ReaderPage.debugTimings = WordTimings.fromJson(raw);
      V3ReaderPage.debugPlayMs = 41840;
      await shoot(
          t,
          'onav-drama-$theme',
          const V3ReaderPage(bookIndex: 40, chapter: 1),
          theme == 'light'
              ? {'bg_v3': 'c-white', 'bible_voice': 'صوت درامي', 'sync_style': 1}
              : {'bible_voice': 'صوت درامي', 'sync_style': 1});
      V3ReaderPage.debugTimings = null;
      V3ReaderPage.debugPlayMs = null;
    });
    testWidgets('onav-new-$theme', (t) async {
      await shoot(
          t,
          'onav-new-$theme',
          const V3ReaderPage(bookIndex: 40, chapter: 1),
          theme == 'light'
              ? {'bg_v3': 'c-white', 'bible_voice': 'العربية الجديدة', 'sync_style': 1}
              : {'bible_voice': 'العربية الجديدة', 'sync_style': 1});
    });
  }

  testWidgets('onav-notice', (t) async {
    // مرقس ٣ (من غير التراكات المحلية القديمة) عشان القارئ يبدأ فان دايك.
    await shoot(t, 'onav-notice', const V3ReaderPage(bookIndex: 40, chapter: 3),
        {'bg_v3': 'c-white', 'bible_voice': 'د.عادل نصحي', 'sync_style': 1},
        tap: 'صوت درامي');
  });
}
