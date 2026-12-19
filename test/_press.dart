import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:engilify/app_state.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'final_test.dart' show host;
import '_shots.dart' show loadFonts;

void main() {
  testWidgets('button press', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 900);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await loadFonts();
      await AppState.init();
      await tester.pumpWidget(host(Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              V3Claude(text: 'استمع للآية', icon: Icons.play_arrow_rounded, height: 44, fontSize: 13, fill: true, onTap: () {}),
              const SizedBox(height: 22),
              V3Claude(text: 'استمع للآية', icon: Icons.play_arrow_rounded, height: 44, fontSize: 13, fill: true, forcePressed: true, onTap: () {}),
              const SizedBox(height: 22),
              V3ClaudeRound(Icons.play_arrow_rounded, size: 44, onTap: () {}),
              const SizedBox(height: 22),
              V3ClaudeChip('مسموع', icon: Icons.graphic_eq_rounded),
            ]),
          ),
        ),
      )));
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/30-button-press.png'));
  });
}
