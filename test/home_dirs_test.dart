import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/home_dir_d.dart';
import 'package:engilify/screens/splash_screen.dart';
import 'package:engilify/widgets.dart';
import 'player_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    final read = <String>[];
    for (var c = 1; c <= 28; c++) { read.add('39:$c'); }
    for (var c = 1; c <= 16; c++) { read.add('40:$c'); }
    for (var c = 1; c <= 5; c++) { read.add('42:$c'); }
    SharedPreferences.setMockInitialValues({'lastBook': 'مرقس', 'lastChapter': 1, 'readChapters': read});
    installAudioVideoMocks();
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });

  Future<void> shootDir(WidgetTester tester, Widget screen, String name) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(screen));
      await Future<void>.delayed(const Duration(milliseconds: 3000));
    });
    debugClearVideoError();
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('flat home (dir D)', (tester) async {
    await shootDir(tester, const HomeDirD(), 'home-dir-d');
  });
  testWidgets('splash', (tester) async {
    await shootDir(tester, const SplashScreen(progress: 0.64), 'splash');
  });
}
