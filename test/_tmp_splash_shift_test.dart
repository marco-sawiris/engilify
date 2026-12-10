import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/screens/splash_screen.dart';

import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
  });

  Future<void> shoot(WidgetTester tester, String name, double scale, double shift) async {
    splashBgScale = scale;
    splashBgShift = shift;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(host(const SplashScreen(progress: 0.93)));
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(SplashScreen));
      await precacheImage(AssetImage(splashImageAsset), ctx);
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump(const Duration(milliseconds: 300));
    final err = tester.takeException();
    if (err != null) debugPrint('SPLASH FAIL $name: $err');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('splashshift/$name.png'));
  }

  testWidgets('a', (t) => shoot(t, 'opt1', 1.10, 30));
  testWidgets('b', (t) => shoot(t, 'opt2', 1.16, 60));
  testWidgets('c', (t) => shoot(t, 'opt3', 1.22, 90));
}
