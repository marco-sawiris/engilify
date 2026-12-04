import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/content/registry.dart';
import 'package:engilify/screens/module_screen.dart';
import 'player_test.dart' show loadCairo, host;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCairo();
    await AppState.init();
    await Bible.load();
  });
  for (final c in [('g1', 'agpeya-terce', 18, 0.0), ('g2', 'agpeya-terce', 18, -900.0), ('g3', 'agpeya-night1', 15, -1500.0), ('g4', 'agpeya-prime', 25, -1100.0)]) {
    testWidgets('agpeya-fix-${c.$1}', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      AppState.bgId.value = 'ph-sanctuary';
      AppState.partNav.value = 'chips';
      final entry = ContentRegistry.byId('agpeya').entries.firstWhere((x) => x.id == c.$2);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(host(EntryScreen(entry: entry)));
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await tester.pump(const Duration(milliseconds: 400));
      final st = tester.state<SectionAccordionState>(find.byType(SectionAccordion));
      st.jumpTo(c.$3);
      for (var k = 0; k < 10; k++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      await tester.pump(const Duration(milliseconds: 600));
      if (c.$4 != 0) { await tester.drag(find.byType(ListView).last, Offset(0, c.$4), warnIfMissed: false); await tester.pump(const Duration(milliseconds: 600)); }
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/agpeya-fix-${c.$1}.png'));
    });
  }
}
