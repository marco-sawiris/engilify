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

  testWidgets('splash variants', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Future<void> shot(Widget w, String n) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(w));
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 250));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('splashnew/$n.png'));
    }

    await shot(const SplashScreen(progress: 0.42), 'v1-withtext');
    await shot(const SplashScreen(progress: 0.42, showText: false, showProgress: false, scrim: false), 'v2-imageonly');
  });
}
