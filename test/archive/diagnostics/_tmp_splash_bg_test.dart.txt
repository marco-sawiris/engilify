import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/screens/splash_screen.dart' as sp;
import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
  });

  testWidgets('splash cover', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    Future<void> shot(double p, String n) async {
      sp.splashBgMode = 4;
      sp.splashImageOverride = '';
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(sp.SplashScreen(progress: p)));
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 200));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('splashbg/$n.png'));
    }
    // 0 skipped
    await shot(1.0, 'en100');
  });
}
