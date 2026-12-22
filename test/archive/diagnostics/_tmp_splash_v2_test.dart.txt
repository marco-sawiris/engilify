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

  testWidgets('splash v2 default', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const SplashScreen(progress: 0.42)));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 250));
    tester.takeException();
    final nameRect = tester.getRect(find.text('إنجىلى فاى'));
    final tagRect = tester.getRect(find.text('كل ما يجمعك بالكتاب المقدس،\nفي مكان واحد'));
    final box = tester.getRect(find.byType(SplashScreen));
    debugPrint('SCREEN $box');
    debugPrint('NAME $nameRect  (top ${(nameRect.top / box.height * 100).toStringAsFixed(1)}% -> ${(nameRect.bottom / box.height * 100).toStringAsFixed(1)}%)');
    debugPrint('TAG  $tagRect  (top ${(tagRect.top / box.height * 100).toStringAsFixed(1)}% -> ${(tagRect.bottom / box.height * 100).toStringAsFixed(1)}%)');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('splashv2/default.png'));
  });
}
