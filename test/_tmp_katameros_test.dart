import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/screens/placeholders.dart';
import 'package:engilify/widgets.dart';
import 'final_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    VideoBackdrop.showDiagnostics = false;
    await loadCairo();
    await AppState.init();
  });

  testWidgets('katameros', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const KatamerosScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    });
    await tester.pump(const Duration(milliseconds: 300));
    tester.takeException();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('katameros/katameros.png'));
  });
}
