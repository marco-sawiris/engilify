import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/tracks.dart';
import 'package:engilify/screens/home_screen.dart';
import 'package:engilify/screens/reader_screen.dart';
import 'package:engilify/widgets.dart';
import 'final_test.dart' show loadCairo, shoot;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    installAudioVideoMocks();
    VideoBackdrop.showDiagnostics = false;
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  testWidgets('app background glow', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    AppState.baseBgId = 'v-appglow';
    await shoot(tester, 'v-appglow', const HomeScreen(), 'appglow-home');
    await shoot(tester, 'v-appglow',
        ReaderScreen(bookIndex: 40, chapter: 1, track: tracks.first, previewVerse: 4, previewGroup: 2),
        'appglow-reader');
    // استنى تيمرات إعادة محاولة الفيديو في الاختبار تخلص
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 8)));
  });
}
