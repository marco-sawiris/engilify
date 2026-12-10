import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/screens/agpeya_screen.dart';
import 'package:engilify/screens/bible_screen.dart';
import 'final_test.dart' show loadCairo, host;
import 'support/plugin_mocks.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    installAudioVideoMocks();
    await loadCairo();
  });

  testWidgets('diag', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    for (final pair in [['bible', const BibleScreen()], ['agpeya', const AgpeyaScreen()]]) {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await Bible.load();
        await tester.pumpWidget(host(pair[1] as Widget));
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      });
      await tester.pump(const Duration(milliseconds: 300));
      final e = tester.takeException();
      final texts = find.byType(Text).evaluate().length;
      final s = find.byType(Scaffold).evaluate().length;
      // ignore: avoid_print
      print('DIAG ${pair[0]} exc=$e texts=$texts scaffolds=$s');
    }
  });
}
