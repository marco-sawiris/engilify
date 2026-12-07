import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/widgets.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    VideoBackdrop.showDiagnostics = false;
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('chapter availability screens', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Future<void> shot(String n) async {
      await tester.pump(const Duration(milliseconds: 250));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('chapavail/$n.png'));
    }

    // 1) قايمة إصحاحات اللاويين مع القارئ عادل نصحي (اللاويين 6 مالوش صوت عنده)
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const ReaderPageScreen(bookIndex: 2, readerName: kReaderNosshyName)));
      await Future<void>.delayed(const Duration(milliseconds: 1300));
    });
    await shot('a-chapter-list');

    // 2) فتح اللاويين 6 من غير صوت: النص + السطر + الزرار
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const ReaderScreen(
        bookIndex: 2,
        chapter: 6,
        missingAudioReader: kReaderNosshyName,
      )));
      await Future<void>.delayed(const Duration(milliseconds: 1300));
    });
    await shot('b-no-audio');

    // 3) قايمة «اسمع بصوت تاني»
    await tester.tap(find.text('اسمع بصوت تاني'));
    await tester.pumpAndSettle();
    await shot('c-other-readers');
  });
}
